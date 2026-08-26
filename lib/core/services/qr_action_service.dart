import 'package:url_launcher/url_launcher.dart';

abstract final class QrActionService {
  static Future<bool> openWeb(String value) async {
    final normalized = value.startsWith('www.') ? 'https://$value' : value;
    final uri = Uri.tryParse(normalized);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return false;
    }
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> call(String phone) {
    return launchUrl(
      Uri(scheme: 'tel', path: phone),
      mode: LaunchMode.externalApplication,
    );
  }

  static Future<bool> composeSms(String phone, {String? message}) {
    final query = (message == null || message.trim().isEmpty)
        ? null
        : _encodeQueryParameters({'body': message.trim()});

    return launchUrl(
      Uri(scheme: 'sms', path: phone, query: query),
      mode: LaunchMode.externalApplication,
    );
  }

  static Future<bool> composeEmail(
    String email, {
    String? subject,
    String? body,
  }) {
    final parameters = <String, String>{
      if (subject != null && subject.trim().isNotEmpty) 'subject': subject.trim(),
      if (body != null && body.trim().isNotEmpty) 'body': body.trim(),
    };

    return launchUrl(
      Uri(
        scheme: 'mailto',
        path: email,
        query: parameters.isEmpty ? null : _encodeQueryParameters(parameters),
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  static String _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (entry) => '${Uri.encodeComponent(entry.key)}='
              '${Uri.encodeComponent(entry.value)}',
        )
        .join('&');
  }
}
