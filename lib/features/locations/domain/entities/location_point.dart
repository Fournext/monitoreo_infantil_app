class LocationPoint {
  final String id;
  final String childCode;
  final String daycareCode;
  final double latitude;
  final double longitude;
  final double accuracy;
  final double? speed;
  final double? heading;
  final bool isInsideArea;
  final DateTime receivedAt;

  const LocationPoint({
    required this.id,
    required this.childCode,
    required this.daycareCode,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.speed,
    this.heading,
    required this.isInsideArea,
    required this.receivedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationPoint &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          childCode == other.childCode &&
          daycareCode == other.daycareCode &&
          latitude == other.latitude &&
          longitude == other.longitude &&
          accuracy == other.accuracy &&
          speed == other.speed &&
          heading == other.heading &&
          isInsideArea == other.isInsideArea &&
          receivedAt == other.receivedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      childCode.hashCode ^
      daycareCode.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      accuracy.hashCode ^
      speed.hashCode ^
      heading.hashCode ^
      isInsideArea.hashCode ^
      receivedAt.hashCode;
}
