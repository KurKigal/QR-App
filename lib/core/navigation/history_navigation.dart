import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/scan_history_item.dart';

void openHistoryItem(BuildContext context, ScanHistoryItem item) {
  if (item.isGenerated) {
    final payload = item.toQrPayload();
    if (payload != null) {
      context.push('/qr-preview', extra: payload);
      return;
    }
  }

  context.push('/result', extra: item.toScanResult());
}
