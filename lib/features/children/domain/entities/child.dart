import '../../../locations/domain/entities/location_point.dart';

enum ChildMonitoringStatus {
  insideArea('INSIDE_AREA', 'Dentro del área'),
  outsideArea('OUTSIDE_AREA', 'Fuera del área'),
  noSignal('NO_SIGNAL', 'Sin señal'),
  unknown('UNKNOWN', 'Desconocido');

  final String code;
  final String label;

  const ChildMonitoringStatus(this.code, this.label);

  static ChildMonitoringStatus fromCode(String? code) {
    if (code == null) return ChildMonitoringStatus.unknown;
    for (final value in ChildMonitoringStatus.values) {
      if (value.code == code.trim().toUpperCase()) {
        return value;
      }
    }
    return ChildMonitoringStatus.unknown;
  }
}

class Child {
  final String id;
  final String code;
  final String daycareCode;
  final String fullName;
  final int age;
  final String status; // ACTIVE, INACTIVE, etc.
  final String? photoUrl;
  final DateTime createdAt;
  
  // Nuevos campos para monitoreo
  final ChildMonitoringStatus monitoringStatus;
  final DateTime? lastLocationAt;
  final bool hasActiveAlert;
  final LocationPoint? lastKnownLocation;

  const Child({
    required this.id,
    required this.code,
    required this.daycareCode,
    required this.fullName,
    required this.age,
    required this.status,
    this.photoUrl,
    required this.createdAt,
    this.monitoringStatus = ChildMonitoringStatus.unknown,
    this.lastLocationAt,
    this.hasActiveAlert = false,
    this.lastKnownLocation,
  });

  Child copyWith({
    String? id,
    String? code,
    String? daycareCode,
    String? fullName,
    int? age,
    String? status,
    String? photoUrl,
    DateTime? createdAt,
    ChildMonitoringStatus? monitoringStatus,
    DateTime? lastLocationAt,
    bool? hasActiveAlert,
    LocationPoint? lastKnownLocation,
  }) {
    return Child(
      id: id ?? this.id,
      code: code ?? this.code,
      daycareCode: daycareCode ?? this.daycareCode,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      status: status ?? this.status,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      monitoringStatus: monitoringStatus ?? this.monitoringStatus,
      lastLocationAt: lastLocationAt ?? this.lastLocationAt,
      hasActiveAlert: hasActiveAlert ?? this.hasActiveAlert,
      lastKnownLocation: lastKnownLocation ?? this.lastKnownLocation,
    );
  }
}
