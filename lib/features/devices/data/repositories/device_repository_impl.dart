import '../../domain/repositories/device_repository.dart';
import '../datasources/device_remote_datasource.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final DeviceRemoteDataSource _remoteDataSource;

  DeviceRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> registerFcmToken({
    required String fcmToken,
    required String platform,
    required String deviceIdentifier,
  }) async {
    await _remoteDataSource.registerFcmToken(
      fcmToken: fcmToken,
      platform: platform,
      deviceIdentifier: deviceIdentifier,
    );
  }
}
