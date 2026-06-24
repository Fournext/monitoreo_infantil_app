import '../entities/child.dart';
import '../repositories/child_repository.dart';

class GetChildrenByDaycareUseCase {
  final ChildRepository _repository;

  GetChildrenByDaycareUseCase(this._repository);

  Future<List<Child>> execute(String daycareCode) async {
    return await _repository.getChildrenByDaycare(daycareCode);
  }

  Future<List<Child>> executeAll() async {
    return await _repository.getLinkedChildren();
  }
}
