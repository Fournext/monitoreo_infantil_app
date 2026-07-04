import '../../../daycares/domain/entities/daycare.dart';
import '../repositories/guardian_repository.dart';

class GetMyDaycaresUseCase {
  final GuardianRepository _repository;

  GetMyDaycaresUseCase(this._repository);

  Future<List<Daycare>> execute() async {
    return await _repository.getMyDaycares();
  }
}
