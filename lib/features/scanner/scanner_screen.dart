import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/services/scan_feedback_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/app_settings.dart';
import '../../data/models/scan_result.dart';
import '../history/history_controller.dart';
import '../settings/settings_controller.dart';
import 'widgets/scanner_controls.dart';
import 'widgets/scanner_overlay.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  bool _handlingResult = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      autoZoom: true,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_handlingResult) unawaited(_safeStart());
      return;
    }

    unawaited(_safeStop());
  }

  Future<void> _safeStart() async {
    try {
      await _controller.start();
    } catch (_) {
      // The scanner errorBuilder owns the user-facing camera state.
    }
  }

  Future<void> _safeStop() async {
    try {
      await _controller.stop();
    } catch (_) {
      // Camera may already be stopped by Android or route transitions.
    }
  }

  Future<void> _handleCapture(BarcodeCapture capture) async {
    if (_handlingResult) return;

    Barcode? detected;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        detected = barcode;
        break;
      }
    }

    if (detected == null) return;

    setState(() => _handlingResult = true);

    AppSettings settings;
    try {
      settings = await ref.read(settingsProvider.future);
    } catch (_) {
      settings = const AppSettings();
    }
    unawaited(ScanFeedbackService.playSuccess(settings));

    await _safeStop();
    if (!mounted) return;

    final result = ScanResult(
      rawValue: detected.rawValue!.trim(),
      displayValue: detected.displayValue,
      format: detected.format.name,
      scannedAt: DateTime.now(),
    );

    await ref.read(historyProvider.notifier).addScan(result);
    if (!mounted) return;

    await context.push('/result', extra: result);

    if (!mounted) return;
    setState(() => _handlingResult = false);
    await _safeStart();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            tapToFocus: true,
            onDetect: _handleCapture,
            errorBuilder: (context, error) => _ScannerError(
              error: error,
              onRetry: _safeStart,
              onBack: context.pop,
            ),
          ),
          const IgnorePointer(child: ScannerOverlay()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ScannerTopBar(onClose: context.pop),
                  const Spacer(),
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: _handlingResult
                          ? Container(
                              key: const ValueKey('detected'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.signal,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                l10n.codeDetected,
                                style: AppTextStyles.eyebrow(
                                  AppColors.lightInk,
                                ),
                              ),
                            )
                          : Text(
                              l10n.alignCode,
                              key: const ValueKey('ready'),
                              textAlign: TextAlign.center,
                              style: AppTextStyles.eyebrow(
                                AppColors.darkInk.withValues(alpha: 0.8),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ScannerControls(controller: _controller),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScannerTopBar extends StatelessWidget {
  const _ScannerTopBar({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Row(
      children: [
        Material(
          color: const Color(0xAA171717),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: onClose,
            borderRadius: BorderRadius.circular(10),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.close_rounded, color: AppColors.darkInk),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.scannerIndex,
                style: AppTextStyles.eyebrow(AppColors.signal),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.qrAndBarcode,
                style: AppTextStyles.eyebrow(
                  AppColors.darkInk.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xAA171717),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.darkInk.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.signal,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                l10n.live,
                style: AppTextStyles.eyebrow(AppColors.darkInk),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScannerError extends StatelessWidget {
  const _ScannerError({
    required this.error,
    required this.onRetry,
    required this.onBack,
  });

  final MobileScannerException error;
  final Future<void> Function() onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final permissionDenied = error.errorCode.name == 'permissionDenied';
    final title = permissionDenied
        ? l10n.cameraAccessRequired
        : l10n.cameraUnavailable;
    final message = permissionDenied
        ? l10n.cameraPermissionMessage
        : l10n.cameraUnavailableMessage;

    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 42,
                color: AppColors.signal,
              ),
              const SizedBox(height: 18),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.cardTitle(AppColors.darkInk),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.body(
                  AppColors.darkInk.withValues(alpha: 0.66),
                ),
              ),
              const SizedBox(height: 22),
              FilledButton(
                onPressed: () => onRetry(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.signal,
                  foregroundColor: AppColors.lightInk,
                ),
                child: Text(l10n.retryCamera),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: onBack, child: Text(l10n.back)),
            ],
          ),
        ),
      ),
    );
  }
}
