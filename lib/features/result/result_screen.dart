import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/ad_service.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/qr_action_service.dart';
import '../../core/services/qr_parser_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../data/models/parsed_scan_content.dart';
import '../../data/models/scan_result.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({required this.result, super.key});

  final ScanResult result;

  Future<void> _copy(
    BuildContext context,
    String value, {
    required String label,
  }) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    _showMessage(context, context.l10n.copiedToClipboard(label));
  }

  Future<void> _runExternalAction(
    BuildContext context,
    Future<bool> Function() action,
  ) async {
    try {
      final launched = await action();
      if (!context.mounted) return;
      if (!launched) _showMessage(context, context.l10n.noCompatibleApp);
    } catch (_) {
      if (!context.mounted) return;
      _showMessage(context, context.l10n.actionOpenError);
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final parsed = QrParserService.parse(result);
    final actions = _buildActions(context, parsed);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: context.pop,
                        icon: const Icon(Icons.arrow_back_rounded),
                        tooltip: l10n.scanAgain,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PrecisionHeader(
                    index: l10n.resultIndex(parsed.type.code),
                    title: l10n.detectedTitle(parsed.type),
                    subtitle:
                        '${result.formatLabel} / ${l10n.scanSourceLabel(result.source)}',
                  ),
                  const SizedBox(height: 26),
                  _ResultCard(parsed: parsed, result: result),
                  if (parsed.type == ScanContentType.url) ...[
                    const SizedBox(height: 12),
                    _UrlSafetyNotice(value: parsed.primaryValue),
                  ],
                  const SizedBox(height: 16),
                  ...actions.expand(
                    (action) => [
                      _ResultAction(
                        label: action.label,
                        icon: action.icon,
                        emphasized: action.emphasized,
                        onTap: action.onTap,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                  _ResultAction(
                    label: l10n.copyRawData,
                    icon: Icons.copy_rounded,
                    emphasized: actions.isEmpty,
                    onTap: () => _copy(
                      context,
                      result.rawValue,
                      label: l10n.rawData,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _ResultAction(
                    label: l10n.scanAgain,
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: context.pop,
                  ),
                  const SizedBox(height: 10),
                  _ResultAction(
                    label: l10n.backHome,
                    icon: Icons.home_outlined,
                    onTap: () => ref.read(adServiceProvider.notifier).onCompletedFlowExit(
                      () {
                        if (context.mounted) context.go('/');
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_ActionSpec> _buildActions(
    BuildContext context,
    ParsedScanContent parsed,
  ) {
    final l10n = context.l10n;

    switch (parsed.type) {
      case ScanContentType.url:
        return [
          _ActionSpec(
            label: l10n.openWebsite,
            icon: Icons.language_rounded,
            emphasized: true,
            onTap: () => _runExternalAction(
              context,
              () => QrActionService.openWeb(parsed.primaryValue),
            ),
          ),
          _ActionSpec(
            label: l10n.copyLink,
            icon: Icons.link_rounded,
            onTap: () => _copy(
              context,
              parsed.primaryValue,
              label: l10n.link,
            ),
          ),
        ];

      case ScanContentType.phone:
        final phone = parsed.detail('PHONE') ?? parsed.primaryValue;
        return [
          _ActionSpec(
            label: l10n.callNumber,
            icon: Icons.call_rounded,
            emphasized: true,
            onTap: () => _runExternalAction(
              context,
              () => QrActionService.call(phone),
            ),
          ),
          _ActionSpec(
            label: l10n.copyNumber,
            icon: Icons.copy_rounded,
            onTap: () => _copy(context, phone, label: l10n.phoneNumber),
          ),
        ];

      case ScanContentType.sms:
        final phone = parsed.detail('PHONE');
        final message = parsed.detail('MESSAGE');
        if (phone == null) return const [];
        return [
          _ActionSpec(
            label: l10n.openMessages,
            icon: Icons.sms_rounded,
            emphasized: true,
            onTap: () => _runExternalAction(
              context,
              () => QrActionService.composeSms(phone, message: message),
            ),
          ),
          _ActionSpec(
            label: l10n.copyNumber,
            icon: Icons.copy_rounded,
            onTap: () => _copy(context, phone, label: l10n.phoneNumber),
          ),
        ];

      case ScanContentType.email:
        final email = parsed.detail('EMAIL');
        if (email == null) return const [];
        return [
          _ActionSpec(
            label: l10n.composeEmail,
            icon: Icons.mail_outline_rounded,
            emphasized: true,
            onTap: () => _runExternalAction(
              context,
              () => QrActionService.composeEmail(
                email,
                subject: parsed.detail('SUBJECT'),
                body: parsed.detail('MESSAGE'),
              ),
            ),
          ),
          _ActionSpec(
            label: l10n.copyEmail,
            icon: Icons.copy_rounded,
            onTap: () => _copy(context, email, label: l10n.email),
          ),
        ];

      case ScanContentType.contact:
        final phone = parsed.detail('PHONE');
        final email = parsed.detail('EMAIL');
        return [
          if (phone != null)
            _ActionSpec(
              label: l10n.callContact,
              icon: Icons.call_rounded,
              emphasized: true,
              onTap: () => _runExternalAction(
                context,
                () => QrActionService.call(phone),
              ),
            ),
          if (email != null)
            _ActionSpec(
              label: l10n.emailContact,
              icon: Icons.mail_outline_rounded,
              emphasized: phone == null,
              onTap: () => _runExternalAction(
                context,
                () => QrActionService.composeEmail(email),
              ),
            ),
        ];

      case ScanContentType.wifi:
        final password = parsed.detail('PASSWORD');
        final ssid = parsed.detail('SSID');
        return [
          if (password != null)
            _ActionSpec(
              label: l10n.copyPassword,
              icon: Icons.password_rounded,
              emphasized: true,
              onTap: () => _copy(
                context,
                password,
                label: l10n.wifiPassword,
              ),
            ),
          if (ssid != null)
            _ActionSpec(
              label: l10n.copyNetworkName,
              icon: Icons.wifi_rounded,
              emphasized: password == null,
              onTap: () => _copy(
                context,
                ssid,
                label: l10n.networkName,
              ),
            ),
        ];

      case ScanContentType.barcode:
        return [
          _ActionSpec(
            label: l10n.copyBarcode,
            icon: Icons.content_copy_rounded,
            emphasized: true,
            onTap: () => _copy(
              context,
              parsed.primaryValue,
              label: l10n.barcode,
            ),
          ),
        ];

      case ScanContentType.text:
        return [
          _ActionSpec(
            label: l10n.copyText,
            icon: Icons.content_copy_rounded,
            emphasized: true,
            onTap: () => _copy(
              context,
              parsed.primaryValue,
              label: l10n.text,
            ),
          ),
        ];
    }
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.parsed, required this.result});

  final ParsedScanContent parsed;
  final ScanResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${l10n.contentTypeLabel(parsed.type)} / ${l10n.details}',
                style: AppTextStyles.eyebrow(AppColors.signal),
              ),
              const Spacer(),
              Text(
                l10n.scanSourceLabel(result.source),
                style: AppTextStyles.eyebrow(
                  colors.onSurface.withValues(alpha: 0.48),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SelectableText(
            parsed.primaryValue,
            style: AppTextStyles.data(colors.onSurface).copyWith(fontSize: 15),
          ),
          if (parsed.details.isNotEmpty) ...[
            const SizedBox(height: 18),
            Divider(color: theme.dividerColor),
            const SizedBox(height: 6),
            ...parsed.details.entries.map(
              (entry) => _DetailRow(
                label: l10n.detailLabel(entry.key),
                value: l10n.detailValue(entry.key, entry.value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 94,
            child: Text(
              label,
              style: AppTextStyles.eyebrow(
                colors.onSurface.withValues(alpha: 0.46),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SelectableText(
              value,
              style: AppTextStyles.data(colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _UrlSafetyNotice extends StatelessWidget {
  const _UrlSafetyNotice({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final secure = value.toLowerCase().startsWith('https://');
    final accent = secure ? AppColors.signal : AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          Icon(
            secure ? Icons.verified_user_outlined : Icons.warning_amber_rounded,
            size: 19,
            color: accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              secure ? l10n.httpsNotice : l10n.httpNotice,
              style: AppTextStyles.eyebrow(colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultAction extends StatelessWidget {
  const _ResultAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = emphasized ? AppColors.signal : colors.surface;
    final foreground = emphasized ? AppColors.lightInk : colors.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: emphasized ? AppColors.lightInk : theme.dividerColor,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: foreground, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.eyebrow(foreground),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_outward_rounded, color: foreground, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionSpec {
  const _ActionSpec({
    required this.label,
    required this.icon,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool emphasized;
}
