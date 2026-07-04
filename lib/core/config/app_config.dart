import 'environment.dart';

class AppConfig {
  static final AppConfig instance = AppConfig._internal();

  final String baseUrl;
  final String websocketBaseUrl;

  AppConfig._internal()
      : baseUrl = Environment.baseUrl,
        websocketBaseUrl = Environment.websocketBaseUrl;
}
