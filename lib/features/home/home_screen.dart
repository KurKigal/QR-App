import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/navigation/history_navigation.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../core/widgets/utility_card.dart';
import '../history/history_controller.dart';
import '../history/widgets/history_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final history = ref.watch(historyProvider);
    final recent = history.asData?.value.take(3).toList() ?? const [];

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            sliver: SliverList.list(
              children: [
                PrecisionHeader(
                  index: l10n.homeIndex,
                  title: l10n.homeTitle,
                  subtitle: l10n.qrAndBarcode,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  height: 210,
                  child: UtilityCard(
                    index: '01',
                    title: l10n.scanCode,
                    subtitle: l10n.scanCodeSubtitle,
                    icon: Icons.qr_code_scanner_rounded,
                    emphasized: true,
                    onTap: () => context.push('/scanner'),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 158,
                        child: UtilityCard(
                          index: '02',
                          title: l10n.gallery,
                          subtitle: l10n.readFromImage,
                          icon: Icons.image_outlined,
                          onTap: () => context.push('/gallery'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: SizedBox(
                        height: 158,
                        child: UtilityCard(
                          index: '03',
                          title: l10n.create,
                          subtitle: l10n.generateQrSubtitle,
                          icon: Icons.add_box_outlined,
                          onTap: () => context.push('/generator'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    Text(
                      l10n.recent(recent.length),
                      style: AppTextStyles.eyebrow(colors.onSurface),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Divider(color: theme.dividerColor)),
                    if (recent.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () => context.go('/history'),
                        child: Text(
                          l10n.viewAll,
                          style: AppTextStyles.eyebrow(colors.onSurface),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                history.when(
                  loading: () => const _RecentLoading(),
                  error: (_, _) => _RecentError(
                    onRetry: () => ref.read(historyProvider.notifier).reload(),
                  ),
                  data: (_) {
                    if (recent.isEmpty) return const _RecentEmpty();
                    return Column(
                      children: recent
                          .map(
                            (item) => HistoryTile(
                              item: item,
                              compact: true,
                              onTap: () => openHistoryItem(context, item),
                              onDelete: () {},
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

class _RecentEmpty extends StatelessWidget {
  const _RecentEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 26),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: theme.dividerColor),
          bottom: BorderSide(color: theme.dividerColor),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.drag_handle_rounded,
            color: colors.onSurface.withValues(alpha: 0.38),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.noActivityYet,
                  style: AppTextStyles.cardTitle(colors.onSurface),
                ),
                const SizedBox(height: 5),
                Text(
                  l10n.recentEmptyDescription,
                  style: AppTextStyles.body(
                    colors.onSurface.withValues(alpha: 0.58),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentLoading extends StatelessWidget {
  const _RecentLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

class _RecentError extends StatelessWidget {
  const _RecentError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.historyLoadError,
              style: AppTextStyles.eyebrow(colors.onSurface),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
