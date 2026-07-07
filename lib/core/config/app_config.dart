import 'environment.dart';

class AppConfig {
  static final AppConfig instance = AppConfig._internal();

  final String baseUrl;
  final String websocketBaseUrl;

  AppConfig._internal()
      : baseUrl = Environment.baseUrl,
        websocketBaseUrl = Environment.websocketBaseUrl;

  String getWebSocketUrl(String childCode, String token) {
    return '$websocketBaseUrl/ws/guardians/me/children/$childCode/live-location?token=$token';
  }
}
