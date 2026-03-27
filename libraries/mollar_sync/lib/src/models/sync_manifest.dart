class SyncManifest {
  const SyncManifest({
    required this.deviceId,
    required this.since,
    required this.tables,
  });

  factory SyncManifest.fromJson(Map<String, dynamic> json) {
    return SyncManifest(
      deviceId: json['deviceId'] as String,
      since: DateTime.fromMillisecondsSinceEpoch(json['since'] as int),
      tables: (json['tables'] as List<dynamic>).cast<String>(),
    );
  }

  final String deviceId;
  final DateTime since;
  final List<String> tables;

  Map<String, dynamic> toJson() => {
        'deviceId': deviceId,
        'since': since.millisecondsSinceEpoch,
        'tables': tables,
      };
}
