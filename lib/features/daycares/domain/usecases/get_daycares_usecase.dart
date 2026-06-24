import '../entities/daycare.dart';
import '../repositories/daycare_repository.dart';

class GetDaycaresUseCase {
  final DaycareRepository _repository;

  GetDaycaresUseCase(this._repository);

  Future<List<Daycare>> execute() async {
    return await _repository.getLinkedDaycares();
  }
}
