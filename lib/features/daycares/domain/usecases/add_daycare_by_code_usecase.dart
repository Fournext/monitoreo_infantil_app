import '../entities/daycare.dart';
import '../repositories/daycare_repository.dart';

class AddDaycareByCodeUseCase {
  final DaycareRepository _repository;

  AddDaycareByCodeUseCase(this._repository);

  Future<Daycare> execute(String code) async {
    return await _repository.addDaycareByCode(code);
  }
}
