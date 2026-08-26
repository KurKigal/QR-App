import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/history_navigation.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../data/models/scan_history_item.dart';
import 'history_controller.dart';
import 'widgets/history_tile.dart';

enum _HistoryFilter { all, scanned, generated }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.clearHistoryQuestion),
          content: Text(l10n.clearHistoryDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.clear),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(historyProvider.notifier).clear();
    }
  }

  List<ScanHistoryItem> _applyFilter(List<ScanHistoryItem> items) {
    return switch (_filter) {
      _HistoryFilter.all => items,
      _HistoryFilter.scanned => items.where((item) => !item.isGenerated).toList(),
      _HistoryFilter.generated => items.where((item) => item.isGenerated).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = ref.watch(historyProvider);
    final allItems = history.asData?.value ?? const <ScanHistoryItem>[];
    final visibleItems = _applyFilter(allItems);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            sliver: SliverList.list(
              children: [
                PrecisionHeader(
                  index: l10n.archiveIndex,
                  title: l10n.history,
                  subtitle: l10n.historyCount(allItems.length),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _FilterBar(
                        selected: _filter,
                        onChanged: (value) => setState(() => _filter = value),
                      ),
                    ),
                    if (allItems.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _confirmClear,
                        icon: const Icon(Icons.delete_sweep_outlined),
                        tooltip: l10n.clearHistoryTooltip,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 18),
                history.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (_, _) => _HistoryError(
                    onRetry: () => ref.read(historyProvider.notifier).reload(),
                  ),
                  data: (_) {
                    if (visibleItems.isEmpty) {
                      return _HistoryEmpty(filtered: allItems.isNotEmpty);
                    }

                    return Column(
                      children: visibleItems
                          .map(
                            (item) => HistoryTile(
                              item: item,
                              onTap: () => openHistoryItem(context, item),
                              onDelete: () => ref
                                  .read(historyProvider.notifier)
                                  .remove(item.id),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.selected, required this.onChanged});

  final _HistoryFilter selected;
  final ValueChanged<_HistoryFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        _FilterButton(
          label: l10n.all,
          active: selected == _HistoryFilter.all,
          onTap: () => onChanged(_HistoryFilter.all),
        ),
        _FilterButton(
          label: l10n.scanned,
          active: selected == _HistoryFilter.scanned,
          onTap: () => onChanged(_HistoryFilter.scanned),
        ),
        _FilterButton(
          label: l10n.created,
          active: selected == _HistoryFilter.generated,
          onTap: () => onChanged(_HistoryFilter.generated),
        ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = active ? AppColors.signal : colors.surface;
    final foreground = active ? AppColors.lightInk : colors.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: active ? AppColors.lightInk : theme.dividerColor,
            ),
          ),
          child: Text(label, style: AppTextStyles.eyebrow(foreground)),
        ),
      ),
    );
  }
}

class _HistoryEmpty extends StatelessWidget {
  const _HistoryEmpty({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72),
      child: Center(
        child: Column(
          children: [
            Icon(
              filtered
                  ? Icons.filter_alt_off_outlined
                  : Icons.history_toggle_off_rounded,
              size: 38,
              color: colors.onSurface.withValues(alpha: 0.34),
            ),
            const SizedBox(height: 14),
            Text(
              filtered ? l10n.noMatchingItems : l10n.emptyArchive,
              style: AppTextStyles.cardTitle(colors.onSurface),
            ),
            const SizedBox(height: 8),
            Text(
              filtered ? l10n.tryAnotherFilter : l10n.historyEmptyDescription,
              textAlign: TextAlign.center,
              style: AppTextStyles.body(
                colors.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryError extends StatelessWidget {
  const _HistoryError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Center(
        child: Column(
          children: [
            Text(
              l10n.historyLoadError,
              style: AppTextStyles.eyebrow(colors.onSurface),
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}
