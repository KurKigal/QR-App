import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ads/ad_service.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/services/qr_export_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../data/models/qr_payload.dart';

class QrPreviewScreen extends ConsumerStatefulWidget {
  const QrPreviewScreen({required this.payload, super.key});

  final QrPayload payload;

  @override
  ConsumerState<QrPreviewScreen> createState() => _QrPreviewScreenState();
}

class _QrPreviewScreenState extends ConsumerState<QrPreviewScreen> {
  final QrExportService _exportService = const QrExportService();

  bool _isSaving = false;
  bool _isSharing = false;

  QrPayload get payload => widget.payload;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: payload.data));
    if (!mounted) return;
    _showMessage(context.l10n.qrDataCopied);
  }

  Future<void> _save() async {
    if (_isSaving || _isSharing) return;

    setState(() => _isSaving = true);
    try {
      await _exportService.saveToGallery(payload);
      if (!mounted) return;
      _showMessage(context.l10n.qrSaved);
    } on GalException {
      if (!mounted) return;
      _showMessage(context.l10n.qrSavePermissionError, error: true);
    } catch (_) {
      if (!mounted) return;
      _showMessage(context.l10n.qrSaveError, error: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _share() async {
    if (_isSaving || _isSharing) return;

    setState(() => _isSharing = true);
    try {
      final result = await _exportService.share(
        payload,
        title: context.l10n.shareQrCode,
      );
      if (!mounted) return;

      if (result.status == ShareResultStatus.success) {
        _showMessage(context.l10n.qrShared);
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage(context.l10n.shareSheetError, error: true);
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _showMessage(String message, {bool error = false}) {
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? colors.error : null,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;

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
                        tooltip: l10n.edit,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PrecisionHeader(
                    index: l10n.resultIndex(payload.type.code),
                    title: l10n.qrReady,
                    subtitle: l10n.qrTypeLabel(payload.type),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.lightInk, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          offset: Offset(3, 3),
                          blurRadius: 0,
                          color: AppColors.signal,
                        ),
                      ],
                    ),
                    child: Center(
                      child: QrImageView(
                        data: payload.data,
                        version: QrVersions.auto,
                        size: 250,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: AppColors.lightInk,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: AppColors.lightInk,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    l10n.qrTypeLabel(payload.type),
                    style: AppTextStyles.eyebrow(AppColors.signal),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    payload.summary,
                    style: AppTextStyles.data(colors.onSurface),
                  ),
                  const SizedBox(height: 22),
                  _PreviewAction(
                    label: _isSaving ? l10n.savingPng : l10n.savePng,
                    icon: Icons.download_rounded,
                    emphasized: true,
                    busy: _isSaving,
                    enabled: !_isSaving && !_isSharing,
                    onTap: _save,
                  ),
                  const SizedBox(height: 10),
                  _PreviewAction(
                    label: _isSharing ? l10n.openingShare : l10n.sharePng,
                    icon: Icons.ios_share_rounded,
                    busy: _isSharing,
                    enabled: !_isSaving && !_isSharing,
                    onTap: _share,
                  ),
                  const SizedBox(height: 10),
                  _PreviewAction(
                    label: l10n.copyQrData,
                    icon: Icons.copy_rounded,
                    enabled: !_isSaving && !_isSharing,
                    onTap: _copy,
                  ),
                  const SizedBox(height: 10),
                  _PreviewAction(
                    label: l10n.edit,
                    icon: Icons.edit_outlined,
                    enabled: !_isSaving && !_isSharing,
                    onTap: context.pop,
                  ),
                  const SizedBox(height: 10),
                  _PreviewAction(
                    label: l10n.backHome,
                    icon: Icons.home_outlined,
                    enabled: !_isSaving && !_isSharing,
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
}

class _PreviewAction extends StatelessWidget {
  const _PreviewAction({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.enabled,
    this.emphasized = false,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final bool emphasized;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final background = emphasized ? AppColors.signal : colors.surface;
    final baseForeground = emphasized ? AppColors.lightInk : colors.onSurface;
    final foreground = enabled
        ? baseForeground
        : baseForeground.withValues(alpha: 0.38);

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: enabled ? onTap : null,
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
              if (busy)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foreground,
                  ),
                )
              else
                Icon(icon, color: foreground, size: 20),
              const SizedBox(width: 12),
              Text(label, style: AppTextStyles.eyebrow(foreground)),
              const Spacer(),
              Icon(Icons.arrow_outward_rounded, color: foreground, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
