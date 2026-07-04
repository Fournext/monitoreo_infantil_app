class LocationPoint {
  final String childCode;
  final String childName;
  final String daycareCode;
  final String daycareName;
  final double latitude;
  final double longitude;
  final double accuracy;
  final bool isInsideArea;
  final String monitoringStatus;
  final DateTime receivedAt;

  const LocationPoint({
    required this.childCode,
    required this.childName,
    required this.daycareCode,
    required this.daycareName,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.isInsideArea,
    required this.monitoringStatus,
    required this.receivedAt,
  });

  // Getters de compatibilidad (por si acaso)
  String get id => '$childCode-${receivedAt.millisecondsSinceEpoch}';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationPoint &&
          runtimeType == other.runtimeType &&
          childCode == other.childCode &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          accuracy == other.accuracy &&
          isInsideArea == other.isInsideArea &&
          monitoringStatus == other.monitoringStatus &&
          receivedAt == other.receivedAt;

  @override
  int get hashCode =>
      childCode.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      accuracy.hashCode ^
      isInsideArea.hashCode ^
      monitoringStatus.hashCode ^
      receivedAt.hashCode;
}
