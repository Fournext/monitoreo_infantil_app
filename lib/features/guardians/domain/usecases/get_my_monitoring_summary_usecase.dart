import '../repositories/guardian_repository.dart';

class GetMyMonitoringSummaryUseCase {
  final GuardianRepository _repository;

  GetMyMonitoringSummaryUseCase(this._repository);

  Future<MonitoringSummary> execute() async {
    return await _repository.getMyMonitoringSummary();
  }
}
