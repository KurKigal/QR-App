import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ads/ad_service.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../data/models/app_settings.dart';
import '../history/history_controller.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmClearHistory(
    BuildContext context,
    WidgetRef ref,
    int count,
  ) async {
    if (count == 0) return;
    final l10n = context.l10n;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final colors = theme.colorScheme;
        final strings = dialogContext.l10n;

        return AlertDialog(
          title: Text(
            strings.clearHistoryQuestion,
            style: AppTextStyles.cardTitle(colors.onSurface),
          ),
          content: Text(
            strings.clearHistoryCountDescription(count),
            style: AppTextStyles.body(
              colors.onSurface.withValues(alpha: 0.68),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.clear),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    await ref.read(historyProvider.notifier).clear();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.historyCleared)),
    );
  }

  Future<void> _openAdPrivacyChoices(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final success = await ref
        .read(adServiceProvider.notifier)
        .showPrivacyOptions();
    if (!success || !context.mounted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.privacyOptionsOpenError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.asData?.value ?? AppSettings(
      language: l10n.isTurkish ? AppLanguage.turkish : AppLanguage.english,
    );
    final history = ref.watch(historyProvider);
    final historyCount = history.asData?.value.length ?? 0;
    final adState = ref.watch(adServiceProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          PrecisionHeader(
            index: l10n.settingsIndex,
            title: l10n.settings,
            subtitle: l10n.preferences,
          ),
          const SizedBox(height: 30),
          _SectionLabel(label: l10n.languageSection, color: colors.onSurface),
          const SizedBox(height: 10),
          _ChoiceOption(
            label: l10n.turkish,
            selected: settings.language == AppLanguage.turkish,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .setLanguage(AppLanguage.turkish),
          ),
          _ChoiceOption(
            label: l10n.english,
            selected: settings.language == AppLanguage.english,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .setLanguage(AppLanguage.english),
          ),
          const SizedBox(height: 30),
          _SectionLabel(label: l10n.appearance, color: colors.onSurface),
          const SizedBox(height: 10),
          _ChoiceOption(
            label: l10n.systemTheme,
            selected: settings.theme == AppThemePreference.system,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .setTheme(AppThemePreference.system),
          ),
          _ChoiceOption(
            label: l10n.lightTheme,
            selected: settings.theme == AppThemePreference.light,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .setTheme(AppThemePreference.light),
          ),
          _ChoiceOption(
            label: l10n.darkTheme,
            selected: settings.theme == AppThemePreference.dark,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .setTheme(AppThemePreference.dark),
          ),
          const SizedBox(height: 30),
          _SectionLabel(
            label: l10n.detectionFeedback,
            color: colors.onSurface,
          ),
          const SizedBox(height: 10),
          _SettingToggle(
            label: l10n.hapticFeedback,
            description: l10n.hapticDescription,
            value: settings.hapticsEnabled,
            onChanged: (value) => ref
                .read(settingsProvider.notifier)
                .setHapticsEnabled(value),
          ),
          _SettingToggle(
            label: l10n.detectionSound,
            description: l10n.soundDescription,
            value: settings.soundEnabled,
            onChanged: (value) => ref
                .read(settingsProvider.notifier)
                .setSoundEnabled(value),
          ),
          const SizedBox(height: 30),
          _SectionLabel(
            label: l10n.privacyAndHistory,
            color: colors.onSurface,
          ),
          const SizedBox(height: 10),
          _SettingToggle(
            label: l10n.saveActivity,
            description: l10n.saveActivityDescription,
            value: settings.historyEnabled,
            onChanged: (value) => ref
                .read(settingsProvider.notifier)
                .setHistoryEnabled(value),
          ),
          if (adState.privacyOptionsRequired)
            _ActionRow(
              label: l10n.adPrivacyChoices,
              description: l10n.adPrivacyChoicesDescription,
              enabled: true,
              icon: Icons.privacy_tip_outlined,
              onTap: () => _openAdPrivacyChoices(context, ref),
            ),
          _ActionRow(
            label: l10n.clearHistory,
            description: l10n.storedItems(historyCount),
            enabled: historyCount > 0,
            icon: Icons.delete_outline_rounded,
            onTap: () => _confirmClearHistory(context, ref, historyCount),
          ),
          if (settingsAsync.hasError) ...[
            const SizedBox(height: 24),
            _SettingsError(
              onRetry: () => ref.read(settingsProvider.notifier).reload(),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.eyebrow(color)),
        const SizedBox(width: 12),
        Expanded(child: Divider(color: Theme.of(context).dividerColor)),
      ],
    );
  }
}

class _ChoiceOption extends StatelessWidget {
  const _ChoiceOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.dividerColor)),
        ),
        child: Row(
          children: [
            Text(label, style: AppTextStyles.body(colors.onSurface)),
            const Spacer(),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: selected ? colors.primary : Colors.transparent,
                border: Border.all(
                  color: selected ? colors.onSurface : theme.dividerColor,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingToggle extends StatelessWidget {
  const _SettingToggle({
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.dividerColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.body(colors.onSurface)),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: AppTextStyles.body(
                      colors.onSurface.withValues(alpha: 0.52),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 22,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: value ? AppColors.signal : colors.surface,
                border: Border.all(
                  color: value ? colors.onSurface : theme.dividerColor,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: value ? AppColors.lightInk : colors.onSurface,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    required this.description,
    required this.enabled,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String description;
  final bool enabled;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = colors.onSurface.withValues(alpha: enabled ? 1 : 0.34);

    return InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: theme.dividerColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.body(foreground)),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: AppTextStyles.body(
                      colors.onSurface.withValues(alpha: enabled ? 0.52 : 0.3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Icon(icon, size: 20, color: foreground),
          ],
        ),
      ),
    );
  }
}

class _SettingsError extends StatelessWidget {
  const _SettingsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.preferencesSaveError,
            style: AppTextStyles.eyebrow(colors.onSurface),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}
