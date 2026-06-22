class AppConstants {
  AppConstants._();

  // App Name
  static const String appName = 'Monitoreo Infantil SIG';

  // Rutas de navegación
  static const String routeSplash = '/';
  static const String routeHome = '/home';
  static const String routeHistory = '/history';
  static const String routeDetail = '/detail';
  static const String routeProfile = '/profile';

  // Claves de SharedPreferences / Storage
  static const String keyFcmToken = 'fcm_token';
  static const String keyAlertHistory = 'alert_history';
  
  // Canales de Notificaciones (Android)
  static const String notificationChannelId = 'high_importance_channel';
  static const String notificationChannelName = 'Alertas de Seguridad de Guardería';
  static const String notificationChannelDescription = 'Canal utilizado para notificar sobre la salida del área de guardería de los niños.';
}
