import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  /// Inicializa las SharedPreferences y retorna una instancia del servicio
  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  /// Guarda una cadena
  Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  /// Recupera una cadena o nulo si no existe
  String? getString(String key) {
    return _prefs.getString(key);
  }

  /// Guarda una lista de cadenas (ej. JSONs serializados)
  Future<bool> setStringList(String key, List<String> value) async {
    return await _prefs.setStringList(key, value);
  }

  /// Recupera una lista de cadenas
  List<String>? getStringList(String key) {
    return _prefs.getStringList(key);
  }

  /// Remueve una clave
  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  /// Limpia todo el almacenamiento local
  Future<bool> clear() async {
    return await _prefs.clear();
  }
}
