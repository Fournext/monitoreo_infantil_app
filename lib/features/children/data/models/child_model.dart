import '../../../locations/data/models/location_point_model.dart';
import '../../domain/entities/child.dart';

class ChildModel extends Child {
  const ChildModel({
    required super.id,
    required super.code,
    required super.daycareCode,
    required super.fullName,
    required super.age,
    required super.status,
    super.photoUrl,
    required super.createdAt,
    super.monitoringStatus,
    super.lastLocationAt,
    super.hasActiveAlert,
    super.lastKnownLocation,
  });

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: json['id'] ?? '',
      code: json['code'] ?? '',
      daycareCode: json['daycare_code'] ?? json['daycareCode'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      age: json['age'] is int ? json['age'] : int.tryParse(json['age']?.toString() ?? '') ?? 0,
      status: json['status'] ?? 'ACTIVE',
      photoUrl: json['photo_url'] ?? json['photoUrl'],
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : (json['createdAt'] != null 
              ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() 
              : DateTime.now()),
      monitoringStatus: ChildMonitoringStatus.fromCode(json['monitoring_status'] ?? json['monitoringStatus']),
      lastLocationAt: json['last_location_at'] != null 
          ? DateTime.tryParse(json['last_location_at']) 
          : (json['lastLocationAt'] != null ? DateTime.tryParse(json['lastLocationAt']) : null),
      hasActiveAlert: json['has_active_alert'] ?? json['hasActiveAlert'] ?? false,
      lastKnownLocation: json['last_known_location'] != null 
          ? LocationPointModel.fromJson(json['last_known_location'] as Map<String, dynamic>) 
          : (json['lastKnownLocation'] != null 
              ? LocationPointModel.fromJson(json['lastKnownLocation'] as Map<String, dynamic>) 
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'daycare_code': daycareCode,
      'full_name': fullName,
      'age': age,
      'status': status,
      'photo_url': photoUrl,
      'created_at': createdAt.toIso8601String(),
      'monitoring_status': monitoringStatus.code,
      'last_location_at': lastLocationAt?.toIso8601String(),
      'has_active_alert': hasActiveAlert,
      'last_known_location': lastKnownLocation != null 
          ? LocationPointModel.fromEntity(lastKnownLocation!).toJson() 
          : null,
    };
  }

  factory ChildModel.fromEntity(Child child) {
    return ChildModel(
      id: child.id,
      code: child.code,
      daycareCode: child.daycareCode,
      fullName: child.fullName,
      age: child.age,
      status: child.status,
      photoUrl: child.photoUrl,
      createdAt: child.createdAt,
      monitoringStatus: child.monitoringStatus,
      lastLocationAt: child.lastLocationAt,
      hasActiveAlert: child.hasActiveAlert,
      lastKnownLocation: child.lastKnownLocation,
    );
  }
}
