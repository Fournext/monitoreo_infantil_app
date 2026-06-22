import '../entities/alert_notification.dart';
import '../repositories/notification_repository.dart';

class SaveNotificationUseCase {
  final NotificationRepository _repository;

  SaveNotificationUseCase(this._repository);

  Future<void> execute(AlertNotification notification) async {
    await _repository.saveNotification(notification);
  }
}
