class ScanResult {
  const ScanResult({
    required this.rawValue,
    required this.format,
    required this.scannedAt,
    this.displayValue,
    this.source = 'camera',
  });

  final String rawValue;
  final String? displayValue;
  final String format;
  final DateTime scannedAt;
  final String source;

  bool get isQrCode => format == 'qrCode';

  String get sourceLabel => source.toUpperCase();

  String get formatLabel {
    final buffer = StringBuffer();

    for (var i = 0; i < format.length; i++) {
      final char = format[i];
      if (i > 0 && char.toUpperCase() == char && char.toLowerCase() != char) {
        buffer.write(' ');
      }
      buffer.write(char.toUpperCase());
    }

    return buffer.toString();
  }
}
