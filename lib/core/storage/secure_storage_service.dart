import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage(
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
        );

  static const String _keyToken = 'access_token';
  static const String _keyGuardianCode = 'guardian_code';
  static const String _keyGuardianName = 'guardian_name';
  static const String _keyMustChangePin = 'must_change_pin';

  Future<void> saveSession({
    required String token,
    required String code,
    required String name,
    required bool mustChangePin,
  }) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyGuardianCode, value: code);
    await _storage.write(key: _keyGuardianName, value: name);
    await _storage.write(key: _keyMustChangePin, value: mustChangePin ? 'true' : 'false');
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  Future<String?> getGuardianCode() async {
    return await _storage.read(key: _keyGuardianCode);
  }

  Future<String?> getGuardianName() async {
    return await _storage.read(key: _keyGuardianName);
  }

  Future<bool> getMustChangePin() async {
    final value = await _storage.read(key: _keyMustChangePin);
    return value == 'true';
  }

  Future<void> updateMustChangePin(bool mustChangePin) async {
    await _storage.write(key: _keyMustChangePin, value: mustChangePin ? 'true' : 'false');
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _keyToken);
    await _storage.delete(key: _keyGuardianCode);
    await _storage.delete(key: _keyGuardianName);
    await _storage.delete(key: _keyMustChangePin);
  }

  Future<bool> hasSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}
