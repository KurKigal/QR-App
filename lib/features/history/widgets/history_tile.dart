import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/services/qr_parser_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/parsed_scan_content.dart';
import '../../../data/models/qr_payload.dart';
import '../../../data/models/scan_history_item.dart';

class HistoryTile extends StatelessWidget {
  const HistoryTile({
    required this.item,
    required this.onTap,
    required this.onDelete,
    this.compact = false,
    super.key,
  });

  final ScanHistoryItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final presentation = _presentation(context, item);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: compact ? 14 : 17),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: theme.dividerColor),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 42,
                child: Text(
                  presentation.code,
                  style: AppTextStyles.eyebrow(AppColors.signal),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          presentation.label,
                          style: AppTextStyles.eyebrow(
                            colors.onSurface.withValues(alpha: 0.52),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.historySourceLabel(item.source),
                          style: AppTextStyles.eyebrow(
                            colors.onSurface.withValues(alpha: 0.34),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      presentation.value,
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.data(colors.onSurface).copyWith(
                        fontSize: compact ? 13 : 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _timestamp(context, item.createdAt),
                      style: AppTextStyles.eyebrow(
                        colors.onSurface.withValues(alpha: 0.34),
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  tooltip: l10n.delete,
                  color: colors.onSurface.withValues(alpha: 0.42),
                )
              else
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 18,
                  color: colors.onSurface.withValues(alpha: 0.42),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static _HistoryPresentation _presentation(
    BuildContext context,
    ScanHistoryItem item,
  ) {
    final l10n = context.l10n;

    if (item.isGenerated) {
      final payload = item.toQrPayload();
      return _HistoryPresentation(
        code: payload?.type.code ?? 'QR',
        label: payload == null ? 'QR' : l10n.qrTypeLabel(payload.type),
        value: payload?.summary ?? item.rawValue,
      );
    }

    final parsed = QrParserService.parse(item.toScanResult());
    return _HistoryPresentation(
      code: parsed.type.code,
      label: l10n.contentTypeLabel(parsed.type),
      value: parsed.primaryValue,
    );
  }

  static String _timestamp(BuildContext context, DateTime value) {
    final local = value.toLocal();
    final now = DateTime.now();
    final sameDay = now.year == local.year &&
        now.month == local.month &&
        now.day == local.day;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    if (sameDay) return context.l10n.todayAt('$hour:$minute');

    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day.$month.${local.year} / $hour:$minute';
  }
}

class _HistoryPresentation {
  const _HistoryPresentation({
    required this.code,
    required this.label,
    required this.value,
  });

  final String code;
  final String label;
  final String value;
}
