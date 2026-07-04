import '../entities/auth_session.dart';
import '../repositories/auth_repository.dart';

class LoginGuardianUseCase {
  final AuthRepository _repository;

  LoginGuardianUseCase(this._repository);

  Future<AuthSession> execute(String code, String pin) async {
    if (code.isEmpty || pin.isEmpty) {
      throw Exception('El código de tutor y el PIN son obligatorios.');
    }
    return await _repository.login(code, pin);
  }
}
