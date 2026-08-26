import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/scan_feedback_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/precision_header.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/scan_result.dart';
import '../history/history_controller.dart';
import '../settings/settings_controller.dart';

class GalleryScanScreen extends ConsumerStatefulWidget {
  const GalleryScanScreen({super.key});

  @override
  ConsumerState<GalleryScanScreen> createState() => _GalleryScanScreenState();
}

class _GalleryScanScreenState extends ConsumerState<GalleryScanScreen> {
  final ImagePicker _picker = ImagePicker();
  late final MobileScannerController _scanner;

  bool _busy = false;
  _GalleryMessage? _message;

  @override
  void initState() {
    super.initState();
    _scanner = MobileScannerController(autoStart: false);
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickAndAnalyze());
  }

  Future<void> _pickAndAnalyze() async {
    if (_busy) return;

    setState(() {
      _busy = true;
      _message = null;
    });

    try {
      final image = await _picker.pickImage(source: ImageSource.gallery);
      if (!mounted) return;

      if (image == null) {
        context.pop();
        return;
      }

      final capture = await _scanner.analyzeImage(image.path);
      if (!mounted) return;

      Barcode? detected;
      if (capture != null) {
        for (final barcode in capture.barcodes) {
          final value = barcode.rawValue?.trim();
          if (value != null && value.isNotEmpty) {
            detected = barcode;
            break;
          }
        }
      }

      if (detected == null) {
        setState(() {
          _busy = false;
          _message = _GalleryMessage.notFound;
        });
        return;
      }

      final result = ScanResult(
        rawValue: detected.rawValue!.trim(),
        displayValue: detected.displayValue,
        format: detected.format.name,
        scannedAt: DateTime.now(),
        source: 'gallery',
      );

      AppSettings settings;
      try {
        settings = await ref.read(settingsProvider.future);
      } catch (_) {
        settings = const AppSettings();
      }
      unawaited(ScanFeedbackService.playSuccess(settings));

      await ref.read(historyProvider.notifier).addScan(result);
      if (!mounted) return;

      context.pushReplacement('/result', extra: result);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = _GalleryMessage.error;
      });
    }
  }

  @override
  void dispose() {
    unawaited(_scanner.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final message = switch (_message) {
      _GalleryMessage.notFound => l10n.noCodeInImage,
      _GalleryMessage.error => l10n.imageAnalyzeError,
      null => l10n.selectImageToScan,
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: _busy ? null : context.pop,
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: l10n.back,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              PrecisionHeader(
                index: l10n.galleryIndex,
                title: l10n.readFromImageTitle,
                subtitle: l10n.qrAndBarcode,
              ),
              const Spacer(),
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: _busy
                      ? Column(
                          key: const ValueKey('busy'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 34,
                              height: 34,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: AppColors.signal,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              l10n.analyzingImage,
                              style: AppTextStyles.eyebrow(colors.onSurface),
                            ),
                          ],
                        )
                      : Column(
                          key: const ValueKey('idle'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.image_search_outlined,
                              size: 54,
                              color: colors.onSurface.withValues(alpha: 0.46),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.eyebrow(
                                colors.onSurface.withValues(alpha: 0.64),
                              ),
                            ),
                            const SizedBox(height: 22),
                            _GalleryAction(
                              label: l10n.chooseAnotherImage,
                              emphasized: true,
                              onTap: _pickAndAnalyze,
                            ),
                            const SizedBox(height: 10),
                            _GalleryAction(
                              label: l10n.backHome,
                              onTap: () => context.go('/'),
                            ),
                          ],
                        ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

enum _GalleryMessage { notFound, error }

class _GalleryAction extends StatelessWidget {
  const _GalleryAction({
    required this.label,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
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
          constraints: const BoxConstraints(minWidth: 230),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: emphasized ? AppColors.lightInk : theme.dividerColor,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.eyebrow(foreground),
          ),
        ),
      ),
    );
  }
}
