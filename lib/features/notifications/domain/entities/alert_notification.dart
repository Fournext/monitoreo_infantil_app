class AlertNotification {
  final String id;
  final String alertCode;
  final String childCode;
  final String childName;
  final String daycareCode;
  final String daycareName;
  final String title;
  final String message;
  final String alertType;
  final String severity;
  final String status; // NEW, VIEWED, RESOLVED
  final DateTime createdAt;

  const AlertNotification({
    required this.id,
    required this.alertCode,
    required this.childCode,
    required this.childName,
    required this.daycareCode,
    required this.daycareName,
    required this.title,
    required this.message,
    required this.alertType,
    required this.severity,
    required this.status,
    required this.createdAt,
  });

  // Getters de compatibilidad con código anterior (que esperaba alertId)
  String get alertId => id.isNotEmpty ? id : alertCode;

  AlertNotification copyWith({
    String? id,
    String? alertCode,
    String? childCode,
    String? childName,
    String? daycareCode,
    String? daycareName,
    String? title,
    String? message,
    String? alertType,
    String? severity,
    String? status,
    DateTime? createdAt,
  }) {
    return AlertNotification(
      id: id ?? this.id,
      alertCode: alertCode ?? this.alertCode,
      childCode: childCode ?? this.childCode,
      childName: childName ?? this.childName,
      daycareCode: daycareCode ?? this.daycareCode,
      daycareName: daycareName ?? this.daycareName,
      title: title ?? this.title,
      message: message ?? this.message,
      alertType: alertType ?? this.alertType,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
