import '../../../children/domain/entities/child.dart';
import '../repositories/guardian_repository.dart';

class GetMyChildrenUseCase {
  final GuardianRepository _repository;

  GetMyChildrenUseCase(this._repository);

  Future<List<Child>> execute() async {
    return await _repository.getMyChildren();
  }
}
