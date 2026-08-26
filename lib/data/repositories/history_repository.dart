import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/storage_keys.dart';
import '../models/scan_history_item.dart';

class HistoryRepository {
  const HistoryRepository();

  static const maxItems = 100;

  Future<List<ScanHistoryItem>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(StorageKeys.history);
    if (encoded == null || encoded.isEmpty) return const [];

    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! List) return const [];

      final items = decoded
          .whereType<Map>()
          .map(
            (item) => ScanHistoryItem.fromJson(
              Map<String, Object?>.from(item),
            ),
          )
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return items.take(maxItems).toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<List<ScanHistoryItem>> add(ScanHistoryItem item) async {
    final current = await load();
    final updated = [
      item,
      ...current.where((existing) => existing.id != item.id),
    ].take(maxItems).toList(growable: false);

    await _persist(updated);
    return updated;
  }

  Future<List<ScanHistoryItem>> remove(String id) async {
    final current = await load();
    final updated = current.where((item) => item.id != id).toList();
    await _persist(updated);
    return updated;
  }

  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(StorageKeys.history);
  }

  Future<void> _persist(List<ScanHistoryItem> items) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await preferences.setString(StorageKeys.history, encoded);
  }
}
