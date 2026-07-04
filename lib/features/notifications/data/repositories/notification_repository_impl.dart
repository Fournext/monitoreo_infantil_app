import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/alert_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../models/alert_notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final DioClient _dioClient;

  NotificationRepositoryImpl(this._dioClient);

  @override
  Future<List<AlertNotification>> getNotifications() async {
    try {
      final response = await _dioClient.get(ApiRoutes.myAlerts);
      if (response.statusCode == 200) {
        final List<dynamic> list = response.data;
        return list.map((item) => AlertNotificationModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Error al obtener el historial de alertas: $e');
    }
  }

  @override
  Future<void> saveNotification(AlertNotification notification) async {
    // Las notificaciones son generadas en backend y enviadas por FCM.
    // Opcionalmente podemos sincronizar de nuevo, pero no es necesario subirla al backend ya que el backend la originó.
  }

  @override
  Future<void> markAsRead(String alertId) async {
    try {
      await _dioClient.patch(ApiRoutes.markAlertViewed(alertId));
    } catch (e) {
      throw Exception('Error al marcar la alerta como leída: $e');
    }
  }

  @override
  Future<void> markAsResolved(String alertId) async {
    try {
      await _dioClient.patch(ApiRoutes.markAlertResolved(alertId));
    } catch (e) {
      throw Exception('Error al marcar la alerta como resuelta: $e');
    }
  }

  @override
  Future<void> clearHistory() async {
    // No se permite borrar el historial de alertas del backend de forma masiva desde la app del tutor por seguridad.
  }
}
