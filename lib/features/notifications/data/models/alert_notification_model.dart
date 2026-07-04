import '../../domain/entities/alert_notification.dart';

class AlertNotificationModel extends AlertNotification {
  const AlertNotificationModel({
    required super.alertCode,
    required super.childCode,
    required super.childName,
    required super.daycareCode,
    required super.daycareName,
    required super.title,
    required super.message,
    required super.alertType,
    required super.severity,
    required super.status,
    required super.createdAt,
  });

  factory AlertNotificationModel.fromJson(Map<String, dynamic> json) {
    // El backend REST retorna 'code', mientras que FCM retorna 'alert_id' o 'alertCode'
    final alertCodeVal = json['code'] ?? json['alert_code'] ?? json['alert_id'] ?? json['alertCode'] ?? '';
    
    return AlertNotificationModel(
      alertCode: alertCodeVal.toString(),
      childCode: json['child_code'] ?? json['childCode'] ?? '',
      childName: json['child_name'] ?? json['childName'] ?? '',
      daycareCode: json['daycare_code'] ?? json['daycareCode'] ?? '',
      daycareName: json['daycare_name'] ?? json['daycareName'] ?? '',
      title: json['title'] ?? 'Alerta de Seguridad',
      message: json['message'] ?? json['body'] ?? 'Se ha detectado una alerta.',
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
      'alert_code': alertCode,
      'child_code': childCode,
      'child_name': childName,
      'daycare_code': daycareCode,
      'daycare_name': daycareName,
      'title': title,
      'message': message,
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
      alertCode: data['alert_id'] ?? data['alert_code'] ?? data['alertCode'] ?? '',
      childCode: data['child_code'] ?? '',
      childName: data['child_name'] ?? '',
      daycareCode: data['daycare_code'] ?? '',
      daycareName: data['daycare_name'] ?? '',
      title: defaultTitle ?? data['title'] ?? 'Alerta de seguridad',
      message: defaultBody ?? data['message'] ?? data['body'] ?? 'El niño salió del área de la guardería.',
      alertType: data['alert_type'] ?? 'UNKNOWN',
      severity: data['severity'] ?? 'WARNING',
      status: data['status'] ?? 'NEW',
      createdAt: data['created_at'] != null
          ? DateTime.tryParse(data['created_at']) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  factory AlertNotificationModel.fromEntity(AlertNotification entity) {
    return AlertNotificationModel(
      alertCode: entity.alertCode,
      childCode: entity.childCode,
      childName: entity.childName,
      daycareCode: entity.daycareCode,
      daycareName: entity.daycareName,
      title: entity.title,
      message: entity.message,
      alertType: entity.alertType,
      severity: entity.severity,
      status: entity.status,
      createdAt: entity.createdAt,
    );
  }
}
