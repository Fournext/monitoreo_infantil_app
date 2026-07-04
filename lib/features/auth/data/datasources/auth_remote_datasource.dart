import 'package:dio/dio.dart';
import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';
import '../models/token_response_model.dart';

class AuthRemoteDataSource {
  final DioClient _dioClient;

  AuthRemoteDataSource(this._dioClient);

  Future<TokenResponseModel> loginGuardian(String code, String pin) async {
    try {
      final response = await _dioClient.post(
        ApiRoutes.guardianLogin,
        data: {
          'guardian_code': code,
          'pin': pin,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return TokenResponseModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw Exception('Error al iniciar sesión: Código o PIN incorrectos.');
      }
    } on DioException catch (e) {
      final message = e.response?.data?['detail'] ?? 'Error de conexión con el servidor.';
      throw Exception(message);
    }
  }

  Future<void> changePin(String currentPin, String newPin) async {
    try {
      final response = await _dioClient.patch(
        ApiRoutes.changePin,
        data: {
          'current_pin': currentPin,
          'new_pin': newPin,
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Error al cambiar el PIN.');
      }
    } on DioException catch (e) {
      final message = e.response?.data?['detail'] ?? 'Error al actualizar el PIN en el servidor.';
      throw Exception(message);
    }
  }
}
