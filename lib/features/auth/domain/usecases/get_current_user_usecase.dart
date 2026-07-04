import '../entities/guardian.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  Future<Guardian?> execute() async {
    final hasSession = await _repository.hasSession();
    if (!hasSession) return null;

    final code = await _repository.getCachedGuardianCode() ?? '';
    final name = await _repository.getCachedGuardianName() ?? '';
    final mustChange = await _repository.getCachedMustChangePin();

    return Guardian(
      id: '',
      code: code,
      fullName: name,
      status: 'ACTIVE',
      mustChangePin: mustChange,
    );
  }
}
