class ApiRoutes {
  ApiRoutes._();

  // Autenticación
  static const String guardianLogin = '/auth/guardian/login';
  static const String changePin = '/auth/guardian/change-pin';
  static const String authMe = '/auth/me';

  // Tutores
  static const String myProfile = '/guardians/me';
  static const String myDaycares = '/guardians/me/daycares';
  static const String myChildren = '/guardians/me/children';
  static const String myAlerts = '/guardians/me/alerts';
  static const String myMonitoringSummary = '/guardians/me/monitoring-summary';

  // Dispositivos (FCM)
  static const String registerFcmToken = '/devices/me/fcm-token';

  // Ubicación por REST
  static String lastLocation(String childCode) => '/children/$childCode/last-location';

  // Alertas
  static String markAlertViewed(String alertCode) => '/alerts/$alertCode/viewed';
  static String markAlertResolved(String alertCode) => '/alerts/$alertCode/resolved';
}
