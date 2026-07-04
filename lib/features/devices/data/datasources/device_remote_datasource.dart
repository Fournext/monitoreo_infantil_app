import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';

class DeviceRemoteDataSource {
  final DioClient _dioClient;

  DeviceRemoteDataSource(this._dioClient);

  Future<void> registerFcmToken({
    required String fcmToken,
    required String platform,
    required String deviceIdentifier,
  }) async {
    try {
      await _dioClient.post(
        ApiRoutes.registerFcmToken,
        data: {
          'fcm_token': fcmToken,
          'platform': platform,
          'device_identifier': deviceIdentifier,
        },
      );
    } catch (e) {
      throw Exception('Error al registrar el token FCM en el servidor: $e');
    }
  }
}
