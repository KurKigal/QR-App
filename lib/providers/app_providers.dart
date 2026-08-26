import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_settings.dart';
import '../features/settings/settings_controller.dart';

final themeModeProvider = Provider<ThemeMode>((ref) {
  final settings = ref.watch(settingsProvider);
  return settings.asData?.value.themeMode ?? ThemeMode.system;
});

final localeProvider = Provider<Locale>((ref) {
  final settings = ref.watch(settingsProvider);
  final storedLocale = settings.asData?.value.locale;
  if (storedLocale != null) return storedLocale;

  final deviceCode = PlatformDispatcher.instance.locale.languageCode;
  return appLanguageFromStorage(
    null,
    fallbackLanguageCode: deviceCode,
  ).locale;
});
