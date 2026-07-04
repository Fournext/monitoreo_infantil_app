import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/location_point_model.dart';

class LocationWebSocketDataSource {
  final SecureStorageService _secureStorage;
  WebSocketChannel? _channel;

  LocationWebSocketDataSource(this._secureStorage);

  /// Conecta al WebSocket de ubicación en tiempo real para un niño específico.
  Stream<LocationPointModel> watchLocation(String childCode) async* {
    final token = await _secureStorage.getToken();
    final wsBase = AppConfig.instance.websocketBaseUrl;
    final url = '$wsBase/ws/guardians/me/children/$childCode/live-location?token=$token';
    
    _channel = WebSocketChannel.connect(Uri.parse(url));
    
    yield* _channel!.stream.map((event) {
      final decoded = jsonDecode(event.toString()) as Map<String, dynamic>;
      return LocationPointModel.fromJson(decoded);
    });
  }

  /// Cierra la conexión WebSocket.
  void disconnect() {
    _channel?.sink.close();
    _channel = null;
  }
}
