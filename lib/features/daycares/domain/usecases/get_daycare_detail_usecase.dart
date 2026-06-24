import '../entities/daycare.dart';
import '../repositories/daycare_repository.dart';

class GetDaycareDetailUseCase {
  final DaycareRepository _repository;

  GetDaycareDetailUseCase(this._repository);

  Future<Daycare?> execute(String code) async {
    return await _repository.getDaycareDetail(code);
  }
}
