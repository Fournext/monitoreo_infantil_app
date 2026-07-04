import '../entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> login(String code, String pin);
  Future<void> changePin(String currentPin, String newPin);
  Future<void> logout();
  Future<bool> hasSession();
  Future<String?> getCachedToken();
  Future<String?> getCachedGuardianCode();
  Future<String?> getCachedGuardianName();
  Future<bool> getCachedMustChangePin();
  Future<void> updateCachedMustChangePin(bool value);
}
