class MeasurementCreate {

  MeasurementCreate({
    required this.value,
    required this.timestamp,
    required this.deviceId,
    required this.parameter,
    this.sessionId,
  });

  factory MeasurementCreate.fromJson(Map<String, dynamic> json) {
    return MeasurementCreate(
      value: json['value'] ?? json['Value'],
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp'] as String) 
          : DateTime.now(),
      deviceId: json['device_id'] as String? ?? 'unknown_dev', 
      parameter: json['parameter'] as String? ?? 'unknown_par',
      sessionId: json['session_id'] as String?, 
    );
  }

  final dynamic value;
  final DateTime timestamp;
  final String deviceId;
  final String parameter;
  final String? sessionId;

  // 1. Verze pro odpověď do Bruna (Převede datum na text pomocí toIso8601String)
  Map<String, dynamic> toJson() {
    return {
      'TimeStamp': timestamp.toIso8601String(),
      'Meta': {
        'dev': deviceId,
        'par': parameter,
        'ses': sessionId ?? 'default', 
      },
      'Value': value,
    };
  }

  // 2. Verze pro MongoDB (Zachová surový DateTime objekt pro Time Series)
  Map<String, dynamic> toMongoJson() {
    return {
      // Nepoužíváme .toIso8601String()! Posíláme přímo objekt DateTime.
      // Balíček mongo_dart ho automaticky převede na ten BSON formát {"$date": ...}, 
      // TimeSeries kolekce to takhle vyžaduje.
      'TimeStamp': timestamp, 
      'Meta': {
        'dev': deviceId,
        'par': parameter,
        'ses': sessionId ?? 'default', 
      },
      'Value': value,
    };
  }
}
