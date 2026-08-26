import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_settings.dart';
import '../../data/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => const SettingsRepository(),
);

final settingsProvider = AsyncNotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends AsyncNotifier<AppSettings> {
  SettingsRepository get _repository => ref.read(settingsRepositoryProvider);

  AppSettings get _current => state.asData?.value ?? const AppSettings();

  @override
  Future<AppSettings> build() => _repository.load();

  Future<void> setTheme(AppThemePreference theme) {
    return _update(_current.copyWith(theme: theme));
  }

  Future<void> setLanguage(AppLanguage language) {
    return _update(_current.copyWith(language: language));
  }

  Future<void> setHapticsEnabled(bool value) {
    return _update(_current.copyWith(hapticsEnabled: value));
  }

  Future<void> setSoundEnabled(bool value) {
    return _update(_current.copyWith(soundEnabled: value));
  }

  Future<void> setHistoryEnabled(bool value) {
    return _update(_current.copyWith(historyEnabled: value));
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.load);
  }

  Future<void> _update(AppSettings next) async {
    state = AsyncData(next);
    try {
      await _repository.save(next);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
    }
  }
}
