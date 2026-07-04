import '../../../auth/domain/entities/guardian.dart';
import '../../../children/domain/entities/child.dart';
import '../../../daycares/domain/entities/daycare.dart';
import '../../domain/repositories/guardian_repository.dart';
import '../datasources/guardian_remote_datasource.dart';

class GuardianRepositoryImpl implements GuardianRepository {
  final GuardianRemoteDataSource _remoteDataSource;

  GuardianRepositoryImpl(this._remoteDataSource);

  @override
  Future<Guardian> getMyProfile() async {
    return await _remoteDataSource.getMyProfile();
  }

  @override
  Future<List<Daycare>> getMyDaycares() async {
    return await _remoteDataSource.getMyDaycares();
  }

  @override
  Future<List<Child>> getMyChildren() async {
    return await _remoteDataSource.getMyChildren();
  }

  @override
  Future<MonitoringSummary> getMyMonitoringSummary() async {
    return await _remoteDataSource.getMyMonitoringSummary();
  }
}
