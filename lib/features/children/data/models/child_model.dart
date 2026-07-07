import '../../../locations/data/models/location_point_model.dart';
import '../../domain/entities/child.dart';

class ChildModel extends Child {
  const ChildModel({
    required super.childCode,
    required super.childName,
    required super.daycareCode,
    required super.daycareName,
    required super.age,
    super.monitoringStatus,
    super.hasActiveAlert,
    super.lastLocationAt,
    super.lastKnownLocation,
  });

  static int _parseAge(dynamic val) {
    if (val == null) return 0;
    if (val is int) return val;
    if (val is double) return val.toInt();
    if (val is String) {
      return int.tryParse(val) ?? (double.tryParse(val)?.toInt() ?? 0);
    }
    return 0;
  }

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      childCode: json['child_code'] ?? json['childCode'] ?? '',
      childName: json['child_name'] ?? json['childName'] ?? '',
      daycareCode: json['daycare_code'] ?? json['daycareCode'] ?? '',
      daycareName: json['daycare_name'] ?? json['daycareName'] ?? '',
      age: _parseAge(json['child_age'] ?? json['childAge'] ?? json['age']),
      monitoringStatus: ChildMonitoringStatus.fromCode(
        json['monitoring_status'] ?? json['monitoringStatus'],
      ),
      hasActiveAlert:
          json['has_active_alert'] ?? json['hasActiveAlert'] ?? false,
      lastLocationAt: json['last_location_at'] != null
          ? DateTime.tryParse(json['last_location_at'])
          : (json['lastLocationAt'] != null
                ? DateTime.tryParse(json['lastLocationAt'])
                : null),
      lastKnownLocation: json['last_known_location'] != null
          ? LocationPointModel.fromJson(
              json['last_known_location'] as Map<String, dynamic>,
            )
          : (json['lastKnownLocation'] != null
                ? LocationPointModel.fromJson(
                    json['lastKnownLocation'] as Map<String, dynamic>,
                  )
                : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'child_code': childCode,
      'child_name': childName,
      'daycare_code': daycareCode,
      'daycare_name': daycareName,
      'child_age': age,
      'monitoring_status': monitoringStatus.code,
      'has_active_alert': hasActiveAlert,
      'last_location_at': lastLocationAt?.toIso8601String(),
      'last_known_location': lastKnownLocation != null
          ? LocationPointModel.fromEntity(lastKnownLocation!).toJson()
          : null,
    };
  }

  factory ChildModel.fromEntity(Child child) {
    return ChildModel(
      childCode: child.childCode,
      childName: child.childName,
      daycareCode: child.daycareCode,
      daycareName: child.daycareName,
      age: child.age,
      monitoringStatus: child.monitoringStatus,
      hasActiveAlert: child.hasActiveAlert,
      lastLocationAt: child.lastLocationAt,
      lastKnownLocation: child.lastKnownLocation,
    );
  }
}
