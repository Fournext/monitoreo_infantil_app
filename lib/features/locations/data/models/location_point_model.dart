import '../../domain/entities/location_point.dart';

class LocationPointModel extends LocationPoint {
  const LocationPointModel({
    required super.id,
    required super.childCode,
    required super.daycareCode,
    required super.latitude,
    required super.longitude,
    required super.accuracy,
    super.speed,
    super.heading,
    required super.isInsideArea,
    required super.receivedAt,
  });

  factory LocationPointModel.fromJson(Map<String, dynamic> json) {
    return LocationPointModel(
      id: json['id'] ?? json['loc_id'] ?? '',
      childCode: json['child_code'] ?? json['childCode'] ?? '',
      daycareCode: json['daycare_code'] ?? json['daycareCode'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      speed: (json['speed'] as num?)?.toDouble(),
      heading: (json['heading'] as num?)?.toDouble(),
      isInsideArea: json['is_inside_area'] ?? json['isInsideArea'] ?? true,
      receivedAt: json['received_at'] != null
          ? DateTime.tryParse(json['received_at']) ?? DateTime.now()
          : (json['receivedAt'] != null
              ? DateTime.tryParse(json['receivedAt']) ?? DateTime.now()
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_code': childCode,
      'daycare_code': daycareCode,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'speed': speed,
      'heading': heading,
      'is_inside_area': isInsideArea,
      'received_at': receivedAt.toIso8601String(),
    };
  }

  factory LocationPointModel.fromEntity(LocationPoint entity) {
    return LocationPointModel(
      id: entity.id,
      childCode: entity.childCode,
      daycareCode: entity.daycareCode,
      latitude: entity.latitude,
      longitude: entity.longitude,
      accuracy: entity.accuracy,
      speed: entity.speed,
      heading: entity.heading,
      isInsideArea: entity.isInsideArea,
      receivedAt: entity.receivedAt,
    );
  }
}
