import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app/app.dart';
import 'app/router/app_router.dart';
import 'core/storage/local_storage_service.dart';
import 'core/services/notification_service.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';

void main() async {
  // Asegurar que los bindings de Flutter estén inicializados
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar variables de entorno (.env)
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    // ignore: avoid_print
    print('[DotEnv Warning] No se pudo cargar el archivo .env: $e');
  }

  // 1. Inicializar Firebase de forma segura
  // Se incluye try-catch para permitir que el proyecto se ejecute y se pruebe de forma simulada
  // incluso antes de que el usuario enlace su proyecto real con Firebase en la consola.
  try {
    await Firebase.initializeApp();
    // ignore: avoid_print
    print('[Firebase] Inicialización exitosa en main.dart.');
  } catch (e) {
    // ignore: avoid_print
    print('[Firebase Init Warning] Firebase no pudo inicializarse. '
        'Esto es normal si no se ha configurado el archivo google-services.json. '
        'La aplicación se ejecutará en modo local/mock. Detalle: $e');
  }

  // 2. Inicializar LocalStorageService (SharedPreferences)
  final localStorageService = await LocalStorageService.init();

  // 3. Inicializar NotificationService (Notificaciones Locales)
  final notificationService = await NotificationService.init(
    onNotificationTap: (payloadStr) {
      if (payloadStr != null && payloadStr.isNotEmpty) {
        try {
          final payloadMap = jsonDecode(payloadStr) as Map<String, dynamic>;
          final alertId = payloadMap['alert_id'] as String;
          AppRouter.navigatorKey.currentContext?.push('/notifications/$alertId');
        } catch (_) {
          // Si el payload es la cadena simple del ID
          AppRouter.navigatorKey.currentContext?.push('/notifications/$payloadStr');
        }
      }
    },
  );

  runApp(
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWithValue(localStorageService),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const MyApp(),
    ),
  );
}
