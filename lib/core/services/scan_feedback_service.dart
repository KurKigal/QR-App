import 'package:flutter/services.dart';

import '../../data/models/app_settings.dart';

abstract final class ScanFeedbackService {
  static Future<void> playSuccess(AppSettings settings) async {
    if (settings.hapticsEnabled) {
      await HapticFeedback.mediumImpact();
    }

    if (settings.soundEnabled) {
      await SystemSound.play(SystemSoundType.click);
    }
  }
}
