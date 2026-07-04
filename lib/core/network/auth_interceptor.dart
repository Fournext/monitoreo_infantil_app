import 'package:dio/dio.dart';
import '../../app/router/app_router.dart';
import '../storage/secure_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final SecureStorageService _secureStorage;

  AuthInterceptor(this._secureStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Evitar agregar token si es la ruta de login
    if (options.path.contains('/auth/guardian/login')) {
      return handler.next(options);
    }

    final token = await _secureStorage.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Si el backend responde 401, limpiar sesión y redirigir a LoginScreen
    if (err.response?.statusCode == 401) {
      await _secureStorage.clearSession();
      
      // Forzar la navegación al Login
      final context = AppRouter.navigatorKey.currentContext;
      if (context != null) {
        AppRouter.router.go('/login');
      }
    }
    return handler.next(err);
  }
}
