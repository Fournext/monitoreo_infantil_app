abstract class DeviceRepository {
  Future<void> registerFcmToken({
    required String fcmToken,
    required String platform,
    required String deviceIdentifier,
  });
}
