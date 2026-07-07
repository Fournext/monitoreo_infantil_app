import 'dart:async';
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'notification_service.dart';

/// Manejador de notificaciones en segundo plano (background/terminated).
/// Debe ser una función top-level y tener la anotación @pragma('vm:entry-point').
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Asegurar que Firebase esté inicializado en este isolate de background
  await Firebase.initializeApp();

  final data = message.data;
  if (data.containsKey('alert_id')) {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Validar pertenencia del niño
      final childCode = data['child_code']?.toString().trim().toUpperCase();
      if (childCode == null) {
        // ignore: avoid_print
        print('[FCM Background] Alerta ignorada: child_code es nulo.');
        return;
      }

      final linkedChildrenJson = prefs.getStringList(AppConstants.keyLinkedChildren) ?? [];
      bool isChildLinked = false;
      for (final childStr in linkedChildrenJson) {
        try {
          final childDecoded = jsonDecode(childStr) as Map<String, dynamic>;
          final cachedCode = childDecoded['child_code'] ?? childDecoded['code'];
          if (cachedCode?.toString().trim().toUpperCase() == childCode) {
            isChildLinked = true;
            break;
          }
        } catch (_) {}
      }

      if (!isChildLinked) {
        // ignore: avoid_print
        print('[FCM Background] Alerta ignorada: el niño $childCode no está vinculado.');
        return;
      }

      final historyJson = prefs.getStringList(AppConstants.keyAlertHistory) ?? [];

      // Validar si la alerta ya está guardada para evitar duplicados
      bool exists = false;
      for (final item in historyJson) {
        final decoded = jsonDecode(item) as Map<String, dynamic>;
        if (decoded['alert_id'] == data['alert_id'] || decoded['alert_code'] == data['alert_id']) {
          exists = true;
          break;
        }
      }

      if (!exists) {
        final normalizedData = {
          'alert_id': data['alert_id'],
          'alert_code': data['alert_id'],
          'child_code': data['child_code'],
          'child_name': data['child_name'],
          'daycare_code': data['daycare_code'],
          'daycare_name': data['daycare_name'],
          'alert_type': data['alert_type'],
          'severity': data['severity'],
          'status': data['status'] ?? 'NEW',
          'created_at': data['created_at'] ?? DateTime.now().toIso8601String(),
        };

        historyJson.insert(0, jsonEncode(normalizedData));
        await prefs.setStringList(AppConstants.keyAlertHistory, historyJson);
      }
    } catch (e) {
      // ignore: avoid_print
      print('[FCM Background Handler Error] $e');
    }
  }
}

class FirebaseMessagingService {
  final FirebaseMessaging _fcm;
  final NotificationService _notificationService;
  
  // Callbacks para interactuar con la capa de presentación / repositorio
  final Future<void> Function(Map<String, dynamic> alertData)? onNewAlertReceived;
  final void Function(String alertId)? onAlertClicked;

  FirebaseMessagingService(
    this._fcm,
    this._notificationService, {
    this.onNewAlertReceived,
    this.onAlertClicked,
  });

  /// Inicializa los escuchadores de Firebase Messaging
  Future<void> init() async {
    // Registrar el handler de segundo plano
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Escuchar mensajes en primer plano (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      await _handleForegroundMessage(message);
    });

    // Escuchar cuando el usuario hace clic en una notificación en segundo plano
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleNotificationClick(message);
    });

    // Procesar notificación inicial si la app fue abierta desde un estado cerrado (Terminated)
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      // Retrasar ligeramente para permitir que la UI cargue
      Timer(const Duration(milliseconds: 1500), () {
        _handleNotificationClick(initialMessage);
      });
    }
  }

  /// Retorna el Token FCM del dispositivo actual
  Future<String?> getFcmToken() async {
    try {
      // ignore: avoid_print
      print('[FCM Service] Solicitando token a Firebase...');
      final token = await _fcm.getToken();
      // ignore: avoid_print
      print('[FCM Service] Token recibido de Firebase: $token');
      if (token != null) {
        // Guardar localmente
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyFcmToken, token);
      }
      return token;
    } catch (e) {
      // ignore: avoid_print
      print('[FCM Service Error] Error al obtener token de Firebase: $e');
      // Si falla, intentamos leer el que tenemos guardado localmente
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(AppConstants.keyFcmToken);
      // ignore: avoid_print
      print('[FCM Service] Usando token de caché local: $cached');
      return cached;
    }
  }

  /// Solicita permisos para notificaciones y retorna el estado actual
  Future<NotificationSettings> requestPermissions() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    return settings;
  }

  /// Obtiene el estado actual de permisos de notificación
  Future<NotificationSettings> getNotificationSettings() async {
    return await _fcm.getNotificationSettings();
  }

  /// Suscribirse a un canal/tema específico
  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
  }

  /// Desuscribirse de un canal/tema
  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
  }

  /// Procesa los mensajes recibidos cuando la app está abierta en primer plano
  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final data = message.data;
    final notification = message.notification;

    // ignore: avoid_print
    print('[FCM Service] Notificación recibida en primer plano!');
    // ignore: avoid_print
    print('[FCM Service] ID Mensaje: ${message.messageId}');
    // ignore: avoid_print
    print('[FCM Service] Datos de payload: $data');
    // ignore: avoid_print
    print('[FCM Service] Título: ${notification?.title}, Cuerpo: ${notification?.body}');

    if (data.containsKey('alert_id')) {
      try {
        final childCode = data['child_code']?.toString().trim().toUpperCase();
        if (childCode == null) {
          // ignore: avoid_print
          print('[FCM Foreground] Alerta ignorada: child_code es nulo.');
          return;
        }

        // Validar pertenencia del niño
        final prefs = await SharedPreferences.getInstance();
        final linkedChildrenJson = prefs.getStringList(AppConstants.keyLinkedChildren) ?? [];
        bool isChildLinked = false;
        for (final childStr in linkedChildrenJson) {
          try {
            final childDecoded = jsonDecode(childStr) as Map<String, dynamic>;
            final cachedCode = childDecoded['child_code'] ?? childDecoded['code'];
            if (cachedCode?.toString().trim().toUpperCase() == childCode) {
              isChildLinked = true;
              break;
            }
          } catch (_) {}
        }

        if (!isChildLinked) {
          // ignore: avoid_print
          print('[FCM Foreground] Alerta ignorada: el niño $childCode no está vinculado.');
          return;
        }

        final normalizedData = {
          'alert_id': data['alert_id'],
          'alert_code': data['alert_id'],
          'child_code': data['child_code'],
          'child_name': data['child_name'],
          'daycare_code': data['daycare_code'],
          'daycare_name': data['daycare_name'],
          'alert_type': data['alert_type'],
          'severity': data['severity'],
          'status': data['status'] ?? 'NEW',
          'created_at': data['created_at'] ?? DateTime.now().toIso8601String(),
        };

        // Guardar mediante callback del repositorio
        if (onNewAlertReceived != null) {
          await onNewAlertReceived!(normalizedData);
        }

        // Mostrar notificación local en la pantalla (HUD)
        final title = notification?.title ?? 'Alerta de Seguridad';
        final body = notification?.body ?? 'Se ha detectado una anomalía.';
        
        await _notificationService.showNotification(
          id: normalizedData['alert_id'].hashCode,
          title: title,
          body: body,
          payload: normalizedData,
        );
      } catch (e) {
        // ignore: avoid_print
        print('[FCM Foreground Processing Error] $e');
      }
    } else if (notification != null) {
      try {
        final title = notification.title ?? 'Notificación Recibida';
        final body = notification.body ?? '';
        
        await _notificationService.showNotification(
          id: notification.hashCode,
          title: title,
          body: body,
          payload: {'alert_id': 'GEN-${notification.hashCode}'},
        );
      } catch (e) {
        // ignore: avoid_print
        print('[FCM Generic Foreground Error] $e');
      }
    }
  }

  /// Procesa el clic de la notificación FCM
  void _handleNotificationClick(RemoteMessage message) {
    final data = message.data;
    if (data.containsKey('alert_id')) {
      final alertId = data['alert_id'] as String;
      if (onAlertClicked != null) {
        onAlertClicked!(alertId);
      }
    }
  }
}
