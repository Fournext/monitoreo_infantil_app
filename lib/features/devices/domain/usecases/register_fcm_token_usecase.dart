import '../repositories/device_repository.dart';

class RegisterFcmTokenUseCase {
  final DeviceRepository _repository;

  RegisterFcmTokenUseCase(this._repository);

  Future<void> execute({
    required String fcmToken,
    required String platform,
    required String deviceIdentifier,
  }) async {
    if (fcmToken.isEmpty) {
      throw Exception('El token FCM no puede estar vacío.');
    }
    await _repository.registerFcmToken(
      fcmToken: fcmToken,
      platform: platform,
      deviceIdentifier: deviceIdentifier,
    );
  }
}
