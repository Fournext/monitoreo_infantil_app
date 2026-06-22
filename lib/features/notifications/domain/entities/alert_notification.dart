class AlertNotification {
  final String alertId;
  final String title;
  final String message;
  final String childCode;
  final String childName;
  final String daycareCode;
  final String daycareName;
  final String alertType;
  final String severity;
  final String status; // NEW, READ, RESOLVED
  final DateTime createdAt;

  const AlertNotification({
    required this.alertId,
    required this.title,
    required this.message,
    required this.childCode,
    required this.childName,
    required this.daycareCode,
    required this.daycareName,
    required this.alertType,
    required this.severity,
    required this.status,
    required this.createdAt,
  });

  AlertNotification copyWith({
    String? alertId,
    String? title,
    String? message,
    String? childCode,
    String? childName,
    String? daycareCode,
    String? daycareName,
    String? alertType,
    String? severity,
    String? status,
    DateTime? createdAt,
  }) {
    return AlertNotification(
      alertId: alertId ?? this.alertId,
      title: title ?? this.title,
      message: message ?? this.message,
      childCode: childCode ?? this.childCode,
      childName: childName ?? this.childName,
      daycareCode: daycareCode ?? this.daycareCode,
      daycareName: daycareName ?? this.daycareName,
      alertType: alertType ?? this.alertType,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
