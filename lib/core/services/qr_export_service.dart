import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/qr_payload.dart';
import '../theme/app_colors.dart';

class QrExportService {
  const QrExportService();

  static const double _canvasSize = 1200;
  static const double _qrSize = 960;

  Future<Uint8List> renderPng(QrPayload payload) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    canvas.drawRect(
      const ui.Rect.fromLTWH(0, 0, _canvasSize, _canvasSize),
      ui.Paint()..color = Colors.white,
    );

    final painter = QrPainter(
      data: payload.data,
      version: QrVersions.auto,
      gapless: true,
      eyeStyle: const QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: AppColors.lightInk,
      ),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: AppColors.lightInk,
      ),
    );

    const offset = (_canvasSize - _qrSize) / 2;
    canvas
      ..save()
      ..translate(offset, offset);
    painter.paint(canvas, const ui.Size(_qrSize, _qrSize));
    canvas.restore();

    final picture = recorder.endRecording();
    final image = await picture.toImage(
      _canvasSize.toInt(),
      _canvasSize.toInt(),
    );

    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode QR image as PNG.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  Future<void> saveToGallery(QrPayload payload) async {
    final bytes = await renderPng(payload);
    await Gal.putImageBytes(bytes, name: _fileStem(payload));
  }

  Future<ShareResult> share(
    QrPayload payload, {
    required String title,
  }) async {
    final bytes = await renderPng(payload);
    final fileName = '${_fileStem(payload)}.png';

    return SharePlus.instance.share(
      ShareParams(
        title: title,
        files: [XFile.fromData(bytes, mimeType: 'image/png')],
        fileNameOverrides: [fileName],
      ),
    );
  }

  String _fileStem(QrPayload payload) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'qr_${payload.type.name}_$timestamp';
  }
}
