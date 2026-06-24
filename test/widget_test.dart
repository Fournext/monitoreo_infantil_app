import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:monitoreo_infantil_app/app/app.dart';
import 'package:monitoreo_infantil_app/core/storage/local_storage_service.dart';
import 'package:monitoreo_infantil_app/core/services/notification_service.dart';
import 'package:monitoreo_infantil_app/core/services/firebase_messaging_service.dart';
import 'package:monitoreo_infantil_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNotificationSettings implements NotificationSettings {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeFirebaseMessagingService implements FirebaseMessagingService {
  @override
  final Future<void> Function(Map<String, dynamic> alertData)? onNewAlertReceived;
  @override
  final void Function(String alertId)? onAlertClicked;

  FakeFirebaseMessagingService({
    this.onNewAlertReceived,
    this.onAlertClicked,
  });

  @override
  Future<void> init() async {}

  @override
  Future<String?> getFcmToken() async => 'mock-fcm-token';

  @override
  Future<NotificationSettings> requestPermissions() async {
    return FakeNotificationSettings();
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async {
    return FakeNotificationSettings();
  }

  @override
  Future<void> subscribeToTopic(String topic) async {}

  @override
  Future<void> unsubscribeFromTopic(String topic) async {}
}

class FakeNotificationService implements NotificationService {
  @override
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {}
}

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Inicializar mock de SharedPreferences para entorno de pruebas
    SharedPreferences.setMockInitialValues({});
    final localStorageService = await LocalStorageService.init();
    
    // Configurar local notifications mock
    final notificationService = FakeNotificationService();
    final fakeFcmService = FakeFirebaseMessagingService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
          notificationServiceProvider.overrideWithValue(notificationService),
          firebaseMessagingServiceProvider.overrideWithValue(fakeFcmService),
        ],
        child: const MyApp(),
      ),
    );

    // Avanzar reloj virtual para permitir que los temporizadores de SplashScreen se completen
    await tester.pump(const Duration(seconds: 3));

    // Verificar que se construye sin errores
    expect(find.byType(MyApp), findsOneWidget);
  });
}
