import '../../../auth/domain/entities/guardian.dart';
import '../repositories/guardian_repository.dart';

class GetMyProfileUseCase {
  final GuardianRepository _repository;

  GetMyProfileUseCase(this._repository);

  Future<Guardian> execute() async {
    return await _repository.getMyProfile();
  }
}
