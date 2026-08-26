import '../../data/models/parsed_scan_content.dart';
import '../../data/models/scan_result.dart';

abstract final class QrParserService {
  static ParsedScanContent parse(ScanResult result) {
    final raw = result.rawValue.trim();

    if (!result.isQrCode) {
      return ParsedScanContent(
        type: ScanContentType.barcode,
        title: result.formatLabel,
        primaryValue: result.displayValue?.trim().isNotEmpty == true
            ? result.displayValue!.trim()
            : raw,
        rawValue: raw,
        details: {
          'FORMAT': result.formatLabel,
        },
      );
    }

    final upper = raw.toUpperCase();

    if (upper.startsWith('WIFI:')) return _parseWifi(raw);
    if (upper.startsWith('BEGIN:VCARD')) return _parseVCard(raw);
    if (upper.startsWith('SMSTO:') || upper.startsWith('SMS:')) {
      return _parseSms(raw);
    }
    if (upper.startsWith('TEL:')) return _parsePhone(raw);
    if (upper.startsWith('MAILTO:')) return _parseEmail(raw);
    if (_looksLikeWebUrl(raw)) return _parseUrl(raw);

    return ParsedScanContent(
      type: ScanContentType.text,
      title: 'TEXT',
      primaryValue: raw,
      rawValue: raw,
    );
  }

  static ParsedScanContent _parseUrl(String raw) {
    final normalized = raw.startsWith('www.') ? 'https://$raw' : raw;
    final uri = Uri.tryParse(normalized);
    final host = uri?.host.isNotEmpty == true ? uri!.host : normalized;

    return ParsedScanContent(
      type: ScanContentType.url,
      title: 'WEB LINK',
      primaryValue: normalized,
      rawValue: raw,
      details: {
        if (host.isNotEmpty) 'HOST': host,
        if (uri?.scheme.isNotEmpty == true) 'PROTOCOL': uri!.scheme.toUpperCase(),
      },
    );
  }

  static ParsedScanContent _parsePhone(String raw) {
    final number = raw.substring(raw.indexOf(':') + 1).trim();
    return ParsedScanContent(
      type: ScanContentType.phone,
      title: 'PHONE NUMBER',
      primaryValue: number,
      rawValue: raw,
      details: {'PHONE': number},
    );
  }

  static ParsedScanContent _parseSms(String raw) {
    final upper = raw.toUpperCase();
    String phone = '';
    String message = '';

    if (upper.startsWith('SMSTO:')) {
      final body = raw.substring(6);
      final separator = body.indexOf(':');
      if (separator == -1) {
        phone = body;
      } else {
        phone = body.substring(0, separator);
        message = body.substring(separator + 1);
      }
    } else {
      final uri = Uri.tryParse(raw);
      if (uri != null) {
        phone = uri.path;
        message = uri.queryParameters['body'] ?? '';
      }
    }

    return ParsedScanContent(
      type: ScanContentType.sms,
      title: 'MESSAGE',
      primaryValue: phone.trim().isEmpty ? raw : phone.trim(),
      rawValue: raw,
      details: {
        if (phone.trim().isNotEmpty) 'PHONE': phone.trim(),
        if (message.trim().isNotEmpty) 'MESSAGE': message.trim(),
      },
    );
  }

  static ParsedScanContent _parseEmail(String raw) {
    final uri = Uri.tryParse(raw);
    final email = uri?.path ?? raw.substring(raw.indexOf(':') + 1);
    final subject = uri?.queryParameters['subject'] ?? '';
    final body = uri?.queryParameters['body'] ?? '';

    return ParsedScanContent(
      type: ScanContentType.email,
      title: 'EMAIL',
      primaryValue: email,
      rawValue: raw,
      details: {
        'EMAIL': email,
        if (subject.isNotEmpty) 'SUBJECT': subject,
        if (body.isNotEmpty) 'MESSAGE': body,
      },
    );
  }

  static ParsedScanContent _parseWifi(String raw) {
    final body = raw.substring(5);
    final fields = _splitEscaped(body, ';');
    final values = <String, String>{};

    for (final field in fields) {
      if (field.isEmpty) continue;
      final separator = _firstUnescapedIndex(field, ':');
      if (separator <= 0) continue;
      final key = field.substring(0, separator).toUpperCase();
      final value = _unescapeWifi(field.substring(separator + 1));
      values[key] = value;
    }

    final ssid = values['S'] ?? 'Wi-Fi';
    final security = values['T'] ?? 'UNKNOWN';
    final password = values['P'] ?? '';
    final hiddenRaw = (values['H'] ?? '').toLowerCase();
    final hidden = hiddenRaw == 'true' || hiddenRaw == 'yes' || hiddenRaw == '1';

    return ParsedScanContent(
      type: ScanContentType.wifi,
      title: 'WI-FI NETWORK',
      primaryValue: ssid,
      rawValue: raw,
      details: {
        'SSID': ssid,
        'SECURITY': security,
        if (password.isNotEmpty) 'PASSWORD': password,
        'HIDDEN': hidden ? 'YES' : 'NO',
      },
    );
  }

  static ParsedScanContent _parseVCard(String raw) {
    final lines = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n');

    String name = '';
    String phone = '';
    String email = '';
    String organization = '';

    for (final line in lines) {
      final upper = line.toUpperCase();
      if (upper.startsWith('FN:')) {
        name = line.substring(line.indexOf(':') + 1).trim();
      } else if (upper.startsWith('TEL') && line.contains(':') && phone.isEmpty) {
        phone = line.substring(line.indexOf(':') + 1).trim();
      } else if (upper.startsWith('EMAIL') && line.contains(':') && email.isEmpty) {
        email = line.substring(line.indexOf(':') + 1).trim();
      } else if (upper.startsWith('ORG:')) {
        organization = line.substring(line.indexOf(':') + 1).trim();
      }
    }

    return ParsedScanContent(
      type: ScanContentType.contact,
      title: 'CONTACT',
      primaryValue: name.isEmpty ? 'vCard' : name,
      rawValue: raw,
      details: {
        if (name.isNotEmpty) 'NAME': name,
        if (phone.isNotEmpty) 'PHONE': phone,
        if (email.isNotEmpty) 'EMAIL': email,
        if (organization.isNotEmpty) 'ORGANIZATION': organization,
      },
    );
  }

  static bool _looksLikeWebUrl(String raw) {
    final lower = raw.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) return true;
    if (lower.startsWith('www.')) return true;
    return false;
  }

  static List<String> _splitEscaped(String input, String separator) {
    final result = <String>[];
    final buffer = StringBuffer();
    var escaped = false;

    for (var i = 0; i < input.length; i++) {
      final char = input[i];
      if (escaped) {
        buffer.write('\\');
        buffer.write(char);
        escaped = false;
        continue;
      }
      if (char == '\\') {
        escaped = true;
        continue;
      }
      if (char == separator) {
        result.add(buffer.toString());
        buffer.clear();
        continue;
      }
      buffer.write(char);
    }

    if (escaped) buffer.write('\\');
    result.add(buffer.toString());
    return result;
  }

  static int _firstUnescapedIndex(String input, String target) {
    var escaped = false;
    for (var i = 0; i < input.length; i++) {
      final char = input[i];
      if (escaped) {
        escaped = false;
        continue;
      }
      if (char == '\\') {
        escaped = true;
        continue;
      }
      if (char == target) return i;
    }
    return -1;
  }

  static String _unescapeWifi(String value) {
    final buffer = StringBuffer();
    var escaped = false;

    for (var i = 0; i < value.length; i++) {
      final char = value[i];
      if (escaped) {
        buffer.write(char);
        escaped = false;
      } else if (char == '\\') {
        escaped = true;
      } else {
        buffer.write(char);
      }
    }

    if (escaped) buffer.write('\\');
    return buffer.toString();
  }
}
