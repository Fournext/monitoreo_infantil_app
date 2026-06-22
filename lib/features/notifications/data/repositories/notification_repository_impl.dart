import 'dart:convert';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../domain/entities/alert_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/alert_notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final LocalStorageService _localStorageService;

  NotificationRepositoryImpl(this._localStorageService);

  @override
  Future<List<AlertNotification>> getNotifications() async {
    final historyList = _localStorageService.getStringList(AppConstants.keyAlertHistory);
    
    if (historyList == null) {
      // Inicializar con alertas mock para demostración en la primera ejecución
      final mockAlerts = _generateMockAlerts();
      final serialized = mockAlerts.map((e) => jsonEncode(e.toJson())).toList();
      await _localStorageService.setStringList(AppConstants.keyAlertHistory, serialized);
      return mockAlerts;
    }

    return historyList.map((str) {
      final json = jsonDecode(str) as Map<String, dynamic>;
      return AlertNotificationModel.fromJson(json);
    }).toList();
  }

  @override
  Future<void> saveNotification(AlertNotification notification) async {
    final notifications = await getNotifications();
    
    // Evitar guardar duplicados
    final exists = notifications.any((element) => element.alertId == notification.alertId);
    if (exists) return;

    final model = AlertNotificationModel(
      alertId: notification.alertId,
      title: notification.title,
      message: notification.message,
      childCode: notification.childCode,
      childName: notification.childName,
      daycareCode: notification.daycareCode,
      daycareName: notification.daycareName,
      alertType: notification.alertType,
      severity: notification.severity,
      status: notification.status,
      createdAt: notification.createdAt,
    );

    notifications.insert(0, model);
    await _saveAll(notifications);
  }

  @override
  Future<void> markAsRead(String alertId) async {
    final notifications = await getNotifications();
    final index = notifications.indexWhere((element) => element.alertId == alertId);
    
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(status: 'READ');
      await _saveAll(notifications);
    }
  }

  @override
  Future<void> markAsResolved(String alertId) async {
    final notifications = await getNotifications();
    final index = notifications.indexWhere((element) => element.alertId == alertId);
    
    if (index != -1) {
      notifications[index] = notifications[index].copyWith(status: 'RESOLVED');
      await _saveAll(notifications);
    }
  }

  @override
  Future<void> clearHistory() async {
    await _localStorageService.setStringList(AppConstants.keyAlertHistory, []);
  }

  Future<void> _saveAll(List<AlertNotification> list) async {
    final serialized = list.map((e) {
      final model = AlertNotificationModel(
        alertId: e.alertId,
        title: e.title,
        message: e.message,
        childCode: e.childCode,
        childName: e.childName,
        daycareCode: e.daycareCode,
        daycareName: e.daycareName,
        alertType: e.alertType,
        severity: e.severity,
        status: e.status,
        createdAt: e.createdAt,
      );
      return jsonEncode(model.toJson());
    }).toList();
    await _localStorageService.setStringList(AppConstants.keyAlertHistory, serialized);
  }

  List<AlertNotificationModel> _generateMockAlerts() {
    final now = DateTime.now();
    return [
      AlertNotificationModel(
        alertId: 'ALT-001',
        title: 'Salida de Zona Permitida',
        message: 'Mateo salió del límite establecido de la guardería.',
        childCode: 'NIN-8F42K',
        childName: 'Mateo',
        daycareCode: 'GUA-SCZ-001',
        daycareName: 'Guardería Los Pinos',
        alertType: 'OUT_OF_AREA',
        severity: 'HIGH',
        status: 'NEW',
        createdAt: now.subtract(const Duration(minutes: 8)),
      ),
      AlertNotificationModel(
        alertId: 'ALT-002',
        title: 'Batería del Sensor Baja',
        message: 'El dispositivo rastreador de Mateo reporta 15% de batería.',
        childCode: 'NIN-8F42K',
        childName: 'Mateo',
        daycareCode: 'GUA-SCZ-001',
        daycareName: 'Guardería Los Pinos',
        alertType: 'LOW_BATTERY',
        severity: 'WARNING',
        status: 'NEW',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AlertNotificationModel(
        alertId: 'ALT-003',
        title: 'Retorno a Zona Segura',
        message: 'Mateo regresó al área autorizada.',
        childCode: 'NIN-8F42K',
        childName: 'Mateo',
        daycareCode: 'GUA-SCZ-001',
        daycareName: 'Guardería Los Pinos',
        alertType: 'RETURN_TO_AREA',
        severity: 'INFO',
        status: 'READ',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ];
  }
}
