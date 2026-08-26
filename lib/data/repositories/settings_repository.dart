import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/storage_keys.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  const SettingsRepository();

  Future<AppSettings> load() async {
    final preferences = await SharedPreferences.getInstance();

    return AppSettings(
      theme: appThemePreferenceFromStorage(
        preferences.getString(StorageKeys.themeMode),
      ),
      language: appLanguageFromStorage(
        preferences.getString(StorageKeys.language),
        fallbackLanguageCode: PlatformDispatcher.instance.locale.languageCode,
      ),
      hapticsEnabled: preferences.getBool(StorageKeys.hapticsEnabled) ?? true,
      soundEnabled: preferences.getBool(StorageKeys.soundEnabled) ?? false,
      historyEnabled: preferences.getBool(StorageKeys.historyEnabled) ?? true,
    );
  }

  Future<void> save(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();

    await Future.wait([
      preferences.setString(StorageKeys.themeMode, settings.theme.storageValue),
      preferences.setString(StorageKeys.language, settings.language.storageValue),
      preferences.setBool(StorageKeys.hapticsEnabled, settings.hapticsEnabled),
      preferences.setBool(StorageKeys.soundEnabled, settings.soundEnabled),
      preferences.setBool(StorageKeys.historyEnabled, settings.historyEnabled),
    ]);
  }
}
