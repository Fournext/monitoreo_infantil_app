enum AppEnvironment { development, production }

class Environment {
  static const AppEnvironment _currentEnv = AppEnvironment.development;

  static String get baseUrl {
    switch (_currentEnv) {
      case AppEnvironment.development:
        // En emuladores Android, 10.0.2.2 apunta a localhost de la máquina host.
        // Si usas un dispositivo físico o iOS, cambia esto a tu IP local.
        return 'http://192.168.0.9:8000/api';
      case AppEnvironment.production:
        return 'https://api.midominio.com/api';
    }
  }

  static String get websocketBaseUrl {
    switch (_currentEnv) {
      case AppEnvironment.development:
        return 'ws://192.168.0.9:8000';
      case AppEnvironment.production:
        return 'wss://api.midominio.com';
    }
  }
}
