import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final targetSize = math.min(constraints.maxWidth * 0.72, 300.0);
        final targetRect = Rect.fromCenter(
          center: Offset(
            constraints.maxWidth / 2,
            constraints.maxHeight * 0.46,
          ),
          width: targetSize,
          height: targetSize,
        );

        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: _ScannerOverlayPainter(targetRect),
        );
      },
    );
  }
}

class _ScannerOverlayPainter extends CustomPainter {
  const _ScannerOverlayPainter(this.targetRect);

  final Rect targetRect;

  @override
  void paint(Canvas canvas, Size size) {
    final layerBounds = Offset.zero & size;
    canvas.saveLayer(layerBounds, Paint());

    canvas.drawRect(
      layerBounds,
      Paint()..color = const Color(0xA8000000),
    );

    final cutout = RRect.fromRectAndRadius(
      targetRect,
      const Radius.circular(18),
    );
    canvas.drawRRect(
      cutout,
      Paint()..blendMode = BlendMode.clear,
    );

    canvas.restore();

    final cornerPaint = Paint()
      ..color = AppColors.signal
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    const cornerLength = 34.0;
    final left = targetRect.left;
    final right = targetRect.right;
    final top = targetRect.top;
    final bottom = targetRect.bottom;

    final corners = <Path>[
      Path()
        ..moveTo(left, top + cornerLength)
        ..lineTo(left, top)
        ..lineTo(left + cornerLength, top),
      Path()
        ..moveTo(right - cornerLength, top)
        ..lineTo(right, top)
        ..lineTo(right, top + cornerLength),
      Path()
        ..moveTo(left, bottom - cornerLength)
        ..lineTo(left, bottom)
        ..lineTo(left + cornerLength, bottom),
      Path()
        ..moveTo(right - cornerLength, bottom)
        ..lineTo(right, bottom)
        ..lineTo(right, bottom - cornerLength),
    ];

    for (final path in corners) {
      canvas.drawPath(path, cornerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScannerOverlayPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect;
  }
}
