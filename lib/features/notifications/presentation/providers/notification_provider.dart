import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/firebase_messaging_service.dart';
import '../../../../app/router/app_router.dart';
import '../../data/models/alert_notification_model.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../../domain/entities/alert_notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/usecases/save_notification_usecase.dart';

// Provider para el servicio de almacenamiento local (se sobrescribirá en main.dart)
final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  throw UnimplementedError('LocalStorageService must be initialized and overridden in main.dart');
});

// Provider del repositorio
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return NotificationRepositoryImpl(dioClient);
});

// Providers de los casos de uso
final getNotificationsUseCaseProvider = Provider<GetNotificationsUseCase>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return GetNotificationsUseCase(repository);
});

final saveNotificationUseCaseProvider = Provider<SaveNotificationUseCase>((ref) {
  final repository = ref.watch(notificationRepositoryProvider);
  return SaveNotificationUseCase(repository);
});

// Notificador del estado de las alertas
class NotificationNotifier extends StateNotifier<AsyncValue<List<AlertNotification>>> {
  final GetNotificationsUseCase _getNotifications;
  final NotificationRepository _repository;
  Timer? _timer;

  NotificationNotifier({
    required GetNotificationsUseCase getNotifications,
    required NotificationRepository repository,
  })  : _getNotifications = getNotifications,
        _repository = repository,
        super(const AsyncValue.loading()) {
    loadNotifications();
    _startPolling();
  }

  void _startPolling() {
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => silentRefresh());
  }

  Future<void> silentRefresh() async {
    try {
      final notifications = await _getNotifications.execute();
      if (mounted) {
        state = AsyncValue.data(notifications);
      }
    } catch (e, stack) {
      // En refresco silencioso no cambiamos el estado si ya tenemos datos previos
      if (state.hasError && !state.hasValue) {
        state = AsyncValue.error(e, stack);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> loadNotifications() async {
    state = const AsyncValue.loading();
    try {
      final notifications = await _getNotifications.execute();
      state = AsyncValue.data(notifications);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addNotification(AlertNotification notification) async {
    final currentList = state.value ?? [];
    if (currentList.any((e) =>
        (e.id.isNotEmpty && e.id == notification.id) ||
        (e.alertCode.isNotEmpty && e.alertCode == notification.alertCode) ||
        (e.id.isNotEmpty && e.id == notification.alertCode) ||
        (notification.id.isNotEmpty && e.alertCode == notification.id))) {
      return;
    }
    
    await _repository.saveNotification(notification);
    state = AsyncValue.data([notification, ...currentList]);
  }

  Future<void> markAsRead(String alertId) async {
    await _repository.markAsRead(alertId);
    final currentList = state.value ?? [];
    state = AsyncValue.data(
      currentList.map((e) => (e.id == alertId || e.alertCode == alertId) ? e.copyWith(status: 'READ') : e).toList(),
    );
  }

  Future<void> markAsResolved(String alertId) async {
    await _repository.markAsResolved(alertId);
    final currentList = state.value ?? [];
    state = AsyncValue.data(
      currentList.map((e) => (e.id == alertId || e.alertCode == alertId) ? e.copyWith(status: 'RESOLVED') : e).toList(),
    );
  }

  Future<void> clearHistory() async {
    await _repository.clearHistory();
    state = const AsyncValue.data([]);
  }
}

// Provider del estado del historial
final notificationHistoryProvider = StateNotifierProvider<NotificationNotifier, AsyncValue<List<AlertNotification>>>((ref) {
  final getNotifications = ref.watch(getNotificationsUseCaseProvider);
  final repository = ref.watch(notificationRepositoryProvider);
  return NotificationNotifier(
    getNotifications: getNotifications,
    repository: repository,
  );
});

// Provider para contar alertas pendientes (nuevas)
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final historyAsync = ref.watch(notificationHistoryProvider);
  return historyAsync.maybeWhen(
    data: (list) => list.where((e) => e.status == 'NEW').length,
    orElse: () => 0,
  );
});

// Provider para el servicio de notificaciones locales (se sobrescribirá en main.dart)
final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError('NotificationService must be initialized and overridden in main.dart');
});

// Provider para la instancia de Firebase Messaging
final firebaseMessagingInstanceProvider = Provider<FirebaseMessaging>((ref) {
  return FirebaseMessaging.instance;
});

// Provider de nuestro FirebaseMessagingService personalizado
final firebaseMessagingServiceProvider = Provider<FirebaseMessagingService>((ref) {
  final fcm = ref.watch(firebaseMessagingInstanceProvider);
  final localNotifications = ref.watch(notificationServiceProvider);
  
  return FirebaseMessagingService(
    fcm,
    localNotifications,
    onNewAlertReceived: (alertMap) async {
      final model = AlertNotificationModel.fromJson(alertMap);
      await ref.read(notificationHistoryProvider.notifier).addNotification(model);
    },
    onAlertClicked: (alertId) {
      AppRouter.navigatorKey.currentContext?.push('/notifications/$alertId');
    },
  );
});

// Provider para filtrar alertas por niño
final notificationsByChildProvider = Provider.family<AsyncValue<List<AlertNotification>>, String>((ref, childCode) {
  final historyAsync = ref.watch(notificationHistoryProvider);
  return historyAsync.whenData(
    (list) => list.where((e) => e.childCode == childCode).toList(),
  );
});

// Provider para filtrar alertas por guardería
final notificationsByDaycareProvider = Provider.family<AsyncValue<List<AlertNotification>>, String>((ref, daycareCode) {
  final historyAsync = ref.watch(notificationHistoryProvider);
  return historyAsync.whenData(
    (list) => list.where((e) => e.daycareCode == daycareCode).toList(),
  );
});

