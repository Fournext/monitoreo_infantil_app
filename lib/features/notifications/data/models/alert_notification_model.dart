import '../../domain/entities/alert_notification.dart';

class AlertNotificationModel extends AlertNotification {
  const AlertNotificationModel({
    required super.alertId,
    required super.title,
    required super.message,
    required super.childCode,
    required super.childName,
    required super.daycareCode,
    required super.daycareName,
    required super.alertType,
    required super.severity,
    required super.status,
    required super.createdAt,
  });

  factory AlertNotificationModel.fromJson(Map<String, dynamic> json) {
    return AlertNotificationModel(
      alertId: json['alert_id'] ?? json['alertId'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      childCode: json['child_code'] ?? json['childCode'] ?? '',
      childName: json['child_name'] ?? json['childName'] ?? '',
      daycareCode: json['daycare_code'] ?? json['daycareCode'] ?? '',
      daycareName: json['daycare_name'] ?? json['daycareName'] ?? '',
      alertType: json['alert_type'] ?? json['alertType'] ?? 'UNKNOWN',
      severity: json['severity'] ?? 'WARNING',
      status: json['status'] ?? 'NEW',
      createdAt: json['created_at'] != null 
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : (json['createdAt'] != null 
              ? DateTime.tryParse(json['createdAt']) ?? DateTime.now() 
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alert_id': alertId,
      'title': title,
      'message': message,
      'child_code': childCode,
      'child_name': childName,
      'daycare_code': daycareCode,
      'daycare_name': daycareName,
      'alert_type': alertType,
      'severity': severity,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AlertNotificationModel.fromFcmPayload(
    Map<String, dynamic> data, {
    String? defaultTitle,
    String? defaultBody,
  }) {
    return AlertNotificationModel(
      alertId: data['alert_id'] ?? '',
      title: defaultTitle ?? data['title'] ?? 'Alerta de seguridad',
      message: defaultBody ?? data['message'] ?? data['body'] ?? 'El niño salió del área de la guardería.',
      childCode: data['child_code'] ?? '',
      childName: data['child_name'] ?? '',
      daycareCode: data['daycare_code'] ?? '',
      daycareName: data['daycare_name'] ?? '',
      alertType: data['alert_type'] ?? 'UNKNOWN',
      severity: data['severity'] ?? 'WARNING',
      status: data['status'] ?? 'NEW',
      createdAt: data['created_at'] != null 
          ? DateTime.tryParse(data['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  AlertNotificationModel copyWithModel({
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
    return AlertNotificationModel(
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
