import 'package:flutter_test/flutter_test.dart';
import 'package:qr_toolkit/data/models/qr_payload.dart';
import 'package:qr_toolkit/data/models/scan_history_item.dart';
import 'package:qr_toolkit/data/models/scan_result.dart';
import 'package:qr_toolkit/data/repositories/history_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const repository = HistoryRepository();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('stores scan and generated history newest first', () async {
    final scan = ScanResult(
      rawValue: 'https://example.com',
      format: 'qrCode',
      scannedAt: DateTime(2026, 8, 24, 12),
    );
    const payload = QrPayload(
      type: QrPayloadType.wifi,
      data: 'WIFI:T:WPA;S:Home;P:12345678;;',
      title: 'WI-FI',
      summary: 'Home',
    );

    await repository.add(ScanHistoryItem.fromScanResult(scan));
    await repository.add(
      ScanHistoryItem.fromQrPayload(
        payload,
        createdAt: DateTime(2026, 8, 24, 13),
      ),
    );

    final items = await repository.load();

    expect(items, hasLength(2));
    expect(items.first.isGenerated, isTrue);
    expect(items.first.toQrPayload()?.summary, 'Home');
    expect(items.last.toScanResult().rawValue, 'https://example.com');
  });

  test('removes one item and clears all history', () async {
    final first = ScanHistoryItem.fromScanResult(
      ScanResult(
        rawValue: 'first',
        format: 'qrCode',
        scannedAt: DateTime(2026, 8, 24, 12),
      ),
    );
    final second = ScanHistoryItem.fromScanResult(
      ScanResult(
        rawValue: 'second',
        format: 'qrCode',
        scannedAt: DateTime(2026, 8, 24, 13),
        source: 'gallery',
      ),
    );

    await repository.add(first);
    await repository.add(second);
    await repository.remove(second.id);

    var items = await repository.load();
    expect(items.map((item) => item.id), [first.id]);

    await repository.clear();
    items = await repository.load();
    expect(items, isEmpty);
  });
}
