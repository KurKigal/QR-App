import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class ScannerControls extends StatelessWidget {
  const ScannerControls({
    required this.controller,
    super.key,
  });

  final MobileScannerController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final torchState = controller.value.torchState;
        final canUseTorch = torchState != TorchState.unavailable;
        final torchOn = torchState == TorchState.on;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _ScannerControlButton(
              label: torchOn ? l10n.flashOn : l10n.flash,
              icon: torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              active: torchOn,
              enabled: canUseTorch,
              onTap: canUseTorch ? controller.toggleTorch : null,
            ),
          ],
        );
      },
    );
  }
}

class _ScannerControlButton extends StatelessWidget {
  const _ScannerControlButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final bool enabled;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = enabled
        ? (active ? AppColors.lightInk : AppColors.darkInk)
        : AppColors.darkInk.withValues(alpha: 0.35);

    return Material(
      color: active ? AppColors.signal : const Color(0xAA171717),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap == null ? null : () => onTap!(),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minWidth: 132),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? AppColors.signal
                  : AppColors.darkInk.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: foreground),
              const SizedBox(width: 9),
              Text(label, style: AppTextStyles.eyebrow(foreground)),
            ],
          ),
        ),
      ),
    );
  }
}
