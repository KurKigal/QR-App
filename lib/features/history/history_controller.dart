import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/qr_payload.dart';
import '../../data/models/scan_history_item.dart';
import '../../data/models/scan_result.dart';
import '../../data/repositories/history_repository.dart';
import '../settings/settings_controller.dart';

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => const HistoryRepository(),
);

final historyProvider =
    AsyncNotifierProvider<HistoryController, List<ScanHistoryItem>>(
  HistoryController.new,
);

class HistoryController extends AsyncNotifier<List<ScanHistoryItem>> {
  HistoryRepository get _repository => ref.read(historyRepositoryProvider);

  Future<bool> _isHistoryEnabled() async {
    try {
      final settings = await ref.read(settingsProvider.future);
      return settings.historyEnabled;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<List<ScanHistoryItem>> build() => _repository.load();

  Future<void> addScan(ScanResult result) async {
    if (!await _isHistoryEnabled()) return;

    final updated = await _repository.add(
      ScanHistoryItem.fromScanResult(result),
    );
    state = AsyncData(updated);
  }

  Future<void> addGenerated(QrPayload payload) async {
    if (!await _isHistoryEnabled()) return;

    final updated = await _repository.add(
      ScanHistoryItem.fromQrPayload(payload),
    );
    state = AsyncData(updated);
  }

  Future<void> remove(String id) async {
    final updated = await _repository.remove(id);
    state = AsyncData(updated);
  }

  Future<void> clear() async {
    await _repository.clear();
    state = const AsyncData([]);
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.load);
  }
}
