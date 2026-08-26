import 'qr_payload.dart';
import 'scan_result.dart';

enum HistoryItemSource { camera, gallery, generated }

extension HistoryItemSourceX on HistoryItemSource {
  String get label => switch (this) {
        HistoryItemSource.camera => 'CAMERA',
        HistoryItemSource.gallery => 'GALLERY',
        HistoryItemSource.generated => 'CREATED',
      };
}

class ScanHistoryItem {
  const ScanHistoryItem({
    required this.id,
    required this.source,
    required this.rawValue,
    required this.format,
    required this.createdAt,
    this.displayValue,
    this.generatedType,
    this.generatedTitle,
    this.generatedSummary,
  });

  final String id;
  final HistoryItemSource source;
  final String rawValue;
  final String? displayValue;
  final String format;
  final DateTime createdAt;
  final QrPayloadType? generatedType;
  final String? generatedTitle;
  final String? generatedSummary;

  bool get isGenerated => source == HistoryItemSource.generated;

  factory ScanHistoryItem.fromScanResult(ScanResult result) {
    return ScanHistoryItem(
      id: '${result.scannedAt.microsecondsSinceEpoch}_${result.source}',
      source: result.source == 'gallery'
          ? HistoryItemSource.gallery
          : HistoryItemSource.camera,
      rawValue: result.rawValue,
      displayValue: result.displayValue,
      format: result.format,
      createdAt: result.scannedAt,
    );
  }

  factory ScanHistoryItem.fromQrPayload(
    QrPayload payload, {
    DateTime? createdAt,
  }) {
    final timestamp = createdAt ?? DateTime.now();
    return ScanHistoryItem(
      id: '${timestamp.microsecondsSinceEpoch}_generated',
      source: HistoryItemSource.generated,
      rawValue: payload.data,
      format: 'qrCode',
      createdAt: timestamp,
      generatedType: payload.type,
      generatedTitle: payload.title,
      generatedSummary: payload.summary,
    );
  }

  ScanResult toScanResult() {
    return ScanResult(
      rawValue: rawValue,
      displayValue: displayValue,
      format: format,
      scannedAt: createdAt,
      source: source == HistoryItemSource.gallery ? 'gallery' : 'camera',
    );
  }

  QrPayload? toQrPayload() {
    final type = generatedType;
    if (!isGenerated || type == null) return null;

    return QrPayload(
      type: type,
      data: rawValue,
      title: generatedTitle ?? type.label,
      summary: generatedSummary ?? rawValue,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'source': source.name,
        'rawValue': rawValue,
        'displayValue': displayValue,
        'format': format,
        'createdAt': createdAt.toIso8601String(),
        'generatedType': generatedType?.name,
        'generatedTitle': generatedTitle,
        'generatedSummary': generatedSummary,
      };

  factory ScanHistoryItem.fromJson(Map<String, Object?> json) {
    final sourceName = json['source'] as String?;
    final generatedTypeName = json['generatedType'] as String?;

    return ScanHistoryItem(
      id: json['id'] as String,
      source: HistoryItemSource.values.firstWhere(
        (value) => value.name == sourceName,
        orElse: () => HistoryItemSource.camera,
      ),
      rawValue: json['rawValue'] as String,
      displayValue: json['displayValue'] as String?,
      format: json['format'] as String? ?? 'qrCode',
      createdAt: DateTime.parse(json['createdAt'] as String),
      generatedType: generatedTypeName == null
          ? null
          : QrPayloadType.values.firstWhere(
              (value) => value.name == generatedTypeName,
              orElse: () => QrPayloadType.text,
            ),
      generatedTitle: json['generatedTitle'] as String?,
      generatedSummary: json['generatedSummary'] as String?,
    );
  }
}
