import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:qr_toolkit/data/models/app_settings.dart';
import 'package:qr_toolkit/data/repositories/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const repository = SettingsRepository();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads safe defaults', () async {
    final settings = await repository.load();
    final expectedLanguage = PlatformDispatcher.instance.locale.languageCode
            .toLowerCase()
            .startsWith('tr')
        ? AppLanguage.turkish
        : AppLanguage.english;

    expect(settings.theme, AppThemePreference.system);
    expect(settings.language, expectedLanguage);
    expect(settings.hapticsEnabled, isTrue);
    expect(settings.soundEnabled, isFalse);
    expect(settings.historyEnabled, isTrue);
  });


  test('resolves supported language from device fallback', () {
    expect(
      appLanguageFromStorage(null, fallbackLanguageCode: 'tr-TR'),
      AppLanguage.turkish,
    );
    expect(
      appLanguageFromStorage(null, fallbackLanguageCode: 'de-DE'),
      AppLanguage.english,
    );
  });

  test('persists all local preferences', () async {
    const expected = AppSettings(
      theme: AppThemePreference.dark,
      language: AppLanguage.turkish,
      hapticsEnabled: false,
      soundEnabled: true,
      historyEnabled: false,
    );

    await repository.save(expected);
    final restored = await repository.load();

    expect(restored.theme, AppThemePreference.dark);
    expect(restored.language, AppLanguage.turkish);
    expect(restored.hapticsEnabled, isFalse);
    expect(restored.soundEnabled, isTrue);
    expect(restored.historyEnabled, isFalse);
  });
}
