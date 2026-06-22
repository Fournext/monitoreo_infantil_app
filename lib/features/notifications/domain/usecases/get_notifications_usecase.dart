import '../entities/alert_notification.dart';
import '../repositories/notification_repository.dart';

class GetNotificationsUseCase {
  final NotificationRepository _repository;

  GetNotificationsUseCase(this._repository);

  Future<List<AlertNotification>> execute() async {
    return await _repository.getNotifications();
  }
}
