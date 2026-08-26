import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_toolkit/core/localization/app_localizations.dart';
import 'package:qr_toolkit/data/models/parsed_scan_content.dart';

void main() {
  test('English strings are returned for English locale', () {
    final l10n = AppLocalizations(const Locale('en'));

    expect(l10n.scanCode, 'SCAN A CODE');
    expect(l10n.backHome, 'BACK HOME');
    expect(l10n.contentTypeLabel(ScanContentType.barcode), 'BARCODE');
  });

  test('Turkish strings are returned for Turkish locale', () {
    final l10n = AppLocalizations(const Locale('tr'));

    expect(l10n.scanCode, 'KOD TARA');
    expect(l10n.backHome, 'ANA SAYFAYA DÖN');
    expect(l10n.contentTypeLabel(ScanContentType.barcode), 'BARKOD');
  });
}
