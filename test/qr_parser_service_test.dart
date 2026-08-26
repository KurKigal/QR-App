import 'package:flutter_test/flutter_test.dart';
import 'package:qr_toolkit/core/services/qr_parser_service.dart';
import 'package:qr_toolkit/data/models/parsed_scan_content.dart';
import 'package:qr_toolkit/data/models/scan_result.dart';

ScanResult scan(
  String value, {
  String format = 'qrCode',
  String? displayValue,
}) {
  return ScanResult(
    rawValue: value,
    displayValue: displayValue,
    format: format,
    scannedAt: DateTime(2026, 8, 24),
  );
}

void main() {
  group('QrParserService', () {
    test('parses https URL', () {
      final parsed = QrParserService.parse(scan('https://example.com/a'));

      expect(parsed.type, ScanContentType.url);
      expect(parsed.primaryValue, 'https://example.com/a');
      expect(parsed.detail('HOST'), 'example.com');
      expect(parsed.detail('PROTOCOL'), 'HTTPS');
    });

    test('normalizes www URL', () {
      final parsed = QrParserService.parse(scan('www.example.com'));

      expect(parsed.type, ScanContentType.url);
      expect(parsed.primaryValue, 'https://www.example.com');
    });

    test('parses phone payload', () {
      final parsed = QrParserService.parse(scan('tel:+905551112233'));

      expect(parsed.type, ScanContentType.phone);
      expect(parsed.detail('PHONE'), '+905551112233');
    });

    test('parses SMSTO payload', () {
      final parsed = QrParserService.parse(
        scan('SMSTO:+905551112233:Merhaba dunya'),
      );

      expect(parsed.type, ScanContentType.sms);
      expect(parsed.detail('PHONE'), '+905551112233');
      expect(parsed.detail('MESSAGE'), 'Merhaba dunya');
    });

    test('parses mailto payload', () {
      final parsed = QrParserService.parse(
        scan('mailto:test@example.com?subject=Hello&body=World'),
      );

      expect(parsed.type, ScanContentType.email);
      expect(parsed.detail('EMAIL'), 'test@example.com');
      expect(parsed.detail('SUBJECT'), 'Hello');
      expect(parsed.detail('MESSAGE'), 'World');
    });

    test('parses generated wifi payload and escaped delimiters', () {
      final parsed = QrParserService.parse(
        scan(r'WIFI:T:WPA;S:Home\;Net;P:pass\:word;H:false;;'),
      );

      expect(parsed.type, ScanContentType.wifi);
      expect(parsed.detail('SSID'), 'Home;Net');
      expect(parsed.detail('PASSWORD'), 'pass:word');
      expect(parsed.detail('SECURITY'), 'WPA');
      expect(parsed.detail('HIDDEN'), 'NO');
    });

    test('parses vCard contact', () {
      final parsed = QrParserService.parse(
        scan(
          'BEGIN:VCARD\n'
          'VERSION:3.0\n'
          'FN:Emir Test\n'
          'TEL:+905551112233\n'
          'EMAIL:emir@example.com\n'
          'END:VCARD',
        ),
      );

      expect(parsed.type, ScanContentType.contact);
      expect(parsed.primaryValue, 'Emir Test');
      expect(parsed.detail('PHONE'), '+905551112233');
      expect(parsed.detail('EMAIL'), 'emir@example.com');
    });

    test('treats non QR formats as barcode', () {
      final parsed = QrParserService.parse(
        scan('8691234567890', format: 'ean13'),
      );

      expect(parsed.type, ScanContentType.barcode);
      expect(parsed.primaryValue, '8691234567890');
      expect(parsed.detail('FORMAT'), 'EAN13');
    });

    test('falls back to text', () {
      final parsed = QrParserService.parse(scan('hello world'));

      expect(parsed.type, ScanContentType.text);
      expect(parsed.primaryValue, 'hello world');
    });
  });
}
