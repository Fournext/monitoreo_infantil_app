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
  static const String routeDaycares = '/daycares';
  static const String routeDaycaresAdd = '/daycares/add';
  static const String routeChildren = '/children';
  static const String routeChildrenAdd = '/children/add';
  static const String routeChildrenSelect = '/children/select';

  // Claves de SharedPreferences / Storage
  static const String keyFcmToken = 'fcm_token';
  static const String keyAlertHistory = 'alert_history';
  static const String keyLinkedDaycares = 'linked_daycares';
  static const String keyLinkedChildren = 'linked_children';
  static const String keyActiveChildCode = 'active_child_code';
  
  // Canales de Notificaciones (Android)
  static const String notificationChannelId = 'high_importance_channel';
  static const String notificationChannelName = 'Alertas de Seguridad de Guardería';
  static const String notificationChannelDescription = 'Canal utilizado para notificar sobre la salida del área de guardería de los niños.';
}
