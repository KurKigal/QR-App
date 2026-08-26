import 'package:flutter/material.dart';

enum AppThemePreference { system, light, dark }

enum AppLanguage { english, turkish }

extension AppThemePreferenceX on AppThemePreference {
  ThemeMode get themeMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  String get storageValue => name;
}

extension AppLanguageX on AppLanguage {
  Locale get locale => switch (this) {
        AppLanguage.english => const Locale('en'),
        AppLanguage.turkish => const Locale('tr'),
      };

  String get storageValue => name;
}

AppThemePreference appThemePreferenceFromStorage(String? value) {
  return AppThemePreference.values.firstWhere(
    (item) => item.name == value,
    orElse: () => AppThemePreference.system,
  );
}

AppLanguage appLanguageFromStorage(
  String? value, {
  String fallbackLanguageCode = 'en',
}) {
  for (final language in AppLanguage.values) {
    if (language.name == value) return language;
  }

  return fallbackLanguageCode.toLowerCase().startsWith('tr')
      ? AppLanguage.turkish
      : AppLanguage.english;
}

class AppSettings {
  const AppSettings({
    this.theme = AppThemePreference.system,
    this.language = AppLanguage.english,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
    this.historyEnabled = true,
  });

  final AppThemePreference theme;
  final AppLanguage language;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final bool historyEnabled;

  ThemeMode get themeMode => theme.themeMode;
  Locale get locale => language.locale;

  AppSettings copyWith({
    AppThemePreference? theme,
    AppLanguage? language,
    bool? hapticsEnabled,
    bool? soundEnabled,
    bool? historyEnabled,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      historyEnabled: historyEnabled ?? this.historyEnabled,
    );
  }
}
