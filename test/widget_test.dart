import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:monitoreo_infantil_app/app/app.dart';
import 'package:monitoreo_infantil_app/core/storage/local_storage_service.dart';
import 'package:monitoreo_infantil_app/core/services/notification_service.dart';
import 'package:monitoreo_infantil_app/features/notifications/presentation/providers/notification_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Inicializar mock de SharedPreferences para entorno de pruebas
    SharedPreferences.setMockInitialValues({});
    final localStorageService = await LocalStorageService.init();
    
    // Configurar local notifications mock
    final notificationService = await NotificationService.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageServiceProvider.overrideWithValue(localStorageService),
          notificationServiceProvider.overrideWithValue(notificationService),
        ],
        child: const MyApp(),
      ),
    );

    // Verificar que se construye sin errores
    expect(find.byType(MyApp), findsOneWidget);
  });
}
