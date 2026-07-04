import '../../domain/entities/location_point.dart';

class LocationPointModel extends LocationPoint {
  const LocationPointModel({
    required super.childCode,
    required super.childName,
    required super.daycareCode,
    required super.daycareName,
    required super.latitude,
    required super.longitude,
    required super.accuracy,
    required super.isInsideArea,
    required super.monitoringStatus,
    required super.receivedAt,
  });

  factory LocationPointModel.fromJson(Map<String, dynamic> json) {
    return LocationPointModel(
      childCode: json['child_code'] ?? json['childCode'] ?? '',
      childName: json['child_name'] ?? json['childName'] ?? '',
      daycareCode: json['daycare_code'] ?? json['daycareCode'] ?? '',
      daycareName: json['daycare_name'] ?? json['daycareName'] ?? '',
      latitude: json['latitude'] is num ? (json['latitude'] as num).toDouble() : double.parse(json['latitude'].toString()),
      longitude: json['longitude'] is num ? (json['longitude'] as num).toDouble() : double.parse(json['longitude'].toString()),
      accuracy: json['accuracy'] is num ? (json['accuracy'] as num).toDouble() : double.parse(json['accuracy']?.toString() ?? '0.0'),
      isInsideArea: json['is_inside_area'] ?? json['isInsideArea'] ?? true,
      monitoringStatus: json['monitoring_status'] ?? json['monitoringStatus'] ?? 'INSIDE_AREA',
      receivedAt: json['received_at'] != null
          ? DateTime.tryParse(json['received_at']) ?? DateTime.now()
          : (json['receivedAt'] != null
              ? DateTime.tryParse(json['receivedAt']) ?? DateTime.now()
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'child_code': childCode,
      'child_name': childName,
      'daycare_code': daycareCode,
      'daycare_name': daycareName,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'is_inside_area': isInsideArea,
      'monitoring_status': monitoringStatus,
      'received_at': receivedAt.toIso8601String(),
    };
  }

  factory LocationPointModel.fromEntity(LocationPoint entity) {
    return LocationPointModel(
      childCode: entity.childCode,
      childName: entity.childName,
      daycareCode: entity.daycareCode,
      daycareName: entity.daycareName,
      latitude: entity.latitude,
      longitude: entity.longitude,
      accuracy: entity.accuracy,
      isInsideArea: entity.isInsideArea,
      monitoringStatus: entity.monitoringStatus,
      receivedAt: entity.receivedAt,
    );
  }
}
