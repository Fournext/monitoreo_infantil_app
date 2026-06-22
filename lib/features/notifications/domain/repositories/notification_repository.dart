import '../entities/alert_notification.dart';

abstract class NotificationRepository {
  /// Obtiene la lista completa de alertas de la base de datos o almacenamiento local.
  Future<List<AlertNotification>> getNotifications();

  /// Guarda una nueva alerta recibida.
  Future<void> saveNotification(AlertNotification notification);

  /// Marca una alerta como leída (vista).
  Future<void> markAsRead(String alertId);

  /// Marca una alerta como resuelta.
  Future<void> markAsResolved(String alertId);

  /// Limpia todo el historial de alertas.
  Future<void> clearHistory();
}
