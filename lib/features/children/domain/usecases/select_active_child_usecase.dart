import '../repositories/child_repository.dart';

class SelectActiveChildUseCase {
  final ChildRepository _repository;

  SelectActiveChildUseCase(this._repository);

  Future<void> execute(String code) async {
    await _repository.setActiveChild(code);
  }
}
