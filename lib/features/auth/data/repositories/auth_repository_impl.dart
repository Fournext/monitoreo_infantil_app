import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _secureStorage;

  AuthRepositoryImpl(this._remoteDataSource, this._secureStorage);

  @override
  Future<AuthSession> login(String code, String pin) async {
    final session = await _remoteDataSource.loginGuardian(code, pin);
    
    // Guardar sesión en almacenamiento seguro
    await _secureStorage.saveSession(
      token: session.accessToken,
      code: session.guardian.code,
      name: session.guardian.fullName,
      mustChangePin: session.guardian.mustChangePin,
    );
    
    return session;
  }

  @override
  Future<void> changePin(String currentPin, String newPin) async {
    await _remoteDataSource.changePin(currentPin, newPin);
    
    // Si el cambio de PIN es exitoso, marcamos mustChangePin como falso localmente
    await _secureStorage.updateMustChangePin(false);
  }

  @override
  Future<void> logout() async {
    await _secureStorage.clearSession();
  }

  @override
  Future<bool> hasSession() async {
    return await _secureStorage.hasSession();
  }

  @override
  Future<String?> getCachedToken() async {
    return await _secureStorage.getToken();
  }

  @override
  Future<String?> getCachedGuardianCode() async {
    return await _secureStorage.getGuardianCode();
  }

  @override
  Future<String?> getCachedGuardianName() async {
    return await _secureStorage.getGuardianName();
  }

  @override
  Future<bool> getCachedMustChangePin() async {
    return await _secureStorage.getMustChangePin();
  }

  @override
  Future<void> updateCachedMustChangePin(bool value) async {
    await _secureStorage.updateMustChangePin(value);
  }
}
