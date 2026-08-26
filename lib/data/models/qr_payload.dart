enum QrPayloadType {
  url,
  text,
  wifi,
  phone,
  sms,
  email,
  contact,
}

extension QrPayloadTypeX on QrPayloadType {
  String get label => switch (this) {
        QrPayloadType.url => 'URL',
        QrPayloadType.text => 'TEXT',
        QrPayloadType.wifi => 'WI-FI',
        QrPayloadType.phone => 'PHONE',
        QrPayloadType.sms => 'SMS',
        QrPayloadType.email => 'EMAIL',
        QrPayloadType.contact => 'CONTACT',
      };

  String get code => switch (this) {
        QrPayloadType.url => '01',
        QrPayloadType.text => '02',
        QrPayloadType.wifi => '03',
        QrPayloadType.phone => '04',
        QrPayloadType.sms => '05',
        QrPayloadType.email => '06',
        QrPayloadType.contact => '07',
      };
}

class QrPayload {
  const QrPayload({
    required this.type,
    required this.data,
    required this.title,
    required this.summary,
  });

  final QrPayloadType type;
  final String data;
  final String title;
  final String summary;
}
