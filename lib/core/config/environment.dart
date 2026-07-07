import 'package:flutter_dotenv/flutter_dotenv.dart';

enum AppEnvironment { development, production }

class Environment {
  static const AppEnvironment _currentEnv = AppEnvironment.development;

  static String get baseUrl {
    switch (_currentEnv) {
      case AppEnvironment.development:
        return dotenv.env['API_BASE_URL'] ?? 'http://192.168.0.9:8000/api';
      case AppEnvironment.production:
        return dotenv.env['API_BASE_URL'] ?? 'https://api.midominio.com/api';
    }
  }

  static String get websocketBaseUrl {
    switch (_currentEnv) {
      case AppEnvironment.development:
        return dotenv.env['WS_BASE_URL'] ?? 'ws://192.168.0.9:8000';
      case AppEnvironment.production:
        return dotenv.env['WS_BASE_URL'] ?? 'wss://api.midominio.com';
    }
  }
}
