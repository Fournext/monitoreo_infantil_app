import '../entities/child.dart';
import '../repositories/child_repository.dart';

class AddChildByCodeUseCase {
  final ChildRepository _repository;

  AddChildByCodeUseCase(this._repository);

  Future<Child> execute(String code, String daycareCode) async {
    return await _repository.addChildByCode(code, daycareCode);
  }
}
