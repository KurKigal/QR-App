enum ScanContentType {
  url,
  phone,
  sms,
  email,
  wifi,
  contact,
  barcode,
  text,
}

extension ScanContentTypeX on ScanContentType {
  String get label => switch (this) {
        ScanContentType.url => 'URL',
        ScanContentType.phone => 'PHONE',
        ScanContentType.sms => 'SMS',
        ScanContentType.email => 'EMAIL',
        ScanContentType.wifi => 'WI-FI',
        ScanContentType.contact => 'CONTACT',
        ScanContentType.barcode => 'BARCODE',
        ScanContentType.text => 'TEXT',
      };

  String get code => switch (this) {
        ScanContentType.url => 'URL',
        ScanContentType.phone => 'TEL',
        ScanContentType.sms => 'SMS',
        ScanContentType.email => 'MAIL',
        ScanContentType.wifi => 'WIFI',
        ScanContentType.contact => 'VCARD',
        ScanContentType.barcode => 'BAR',
        ScanContentType.text => 'TXT',
      };
}

class ParsedScanContent {
  const ParsedScanContent({
    required this.type,
    required this.title,
    required this.primaryValue,
    required this.rawValue,
    this.details = const {},
  });

  final ScanContentType type;
  final String title;
  final String primaryValue;
  final String rawValue;
  final Map<String, String> details;

  String? detail(String key) {
    final value = details[key];
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }
}
