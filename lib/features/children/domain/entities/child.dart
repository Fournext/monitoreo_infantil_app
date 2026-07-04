import '../../../locations/domain/entities/location_point.dart';

enum ChildMonitoringStatus {
  insideArea('INSIDE_AREA', 'Dentro del área'),
  outsideArea('OUTSIDE_AREA', 'Fuera del área'),
  noSignal('NO_SIGNAL', 'Sin señal'),
  noLocation('NO_LOCATION', 'Sin información de ubicación'),
  unknown('UNKNOWN', 'Desconocido');

  final String code;
  final String label;

  const ChildMonitoringStatus(this.code, this.label);

  static ChildMonitoringStatus fromCode(String? code) {
    if (code == null) return ChildMonitoringStatus.unknown;
    final normalized = code.trim().toUpperCase();
    for (final value in ChildMonitoringStatus.values) {
      if (value.code == normalized) {
        return value;
      }
    }
    return ChildMonitoringStatus.unknown;
  }
}

class Child {
  final String childCode;
  final String childName;
  final String daycareCode;
  final String daycareName;
  final ChildMonitoringStatus monitoringStatus;
  final int age;
  final bool hasActiveAlert;
  final DateTime? lastLocationAt;

  // Opcional para cache de telemetría local
  final LocationPoint? lastKnownLocation;

  const Child({
    required this.childCode,
    required this.childName,
    required this.daycareCode,
    required this.daycareName,
    this.monitoringStatus = ChildMonitoringStatus.unknown,
    required this.age,
    this.hasActiveAlert = false,
    this.lastLocationAt,
    this.lastKnownLocation,
  });

  // Getters de compatibilidad con código anterior
  String get code => childCode;
  String get fullName => childName;

  Child copyWith({
    String? childCode,
    String? childName,
    String? daycareCode,
    String? daycareName,
    ChildMonitoringStatus? monitoringStatus,
    int? age,
    bool? hasActiveAlert,
    DateTime? lastLocationAt,
    LocationPoint? lastKnownLocation,
  }) {
    return Child(
      childCode: childCode ?? this.childCode,
      childName: childName ?? this.childName,
      daycareCode: daycareCode ?? this.daycareCode,
      daycareName: daycareName ?? this.daycareName,
      monitoringStatus: monitoringStatus ?? this.monitoringStatus,
      age: age ?? this.age,
      hasActiveAlert: hasActiveAlert ?? this.hasActiveAlert,
      lastLocationAt: lastLocationAt ?? this.lastLocationAt,
      lastKnownLocation: lastKnownLocation ?? this.lastKnownLocation,
    );
  }
}
