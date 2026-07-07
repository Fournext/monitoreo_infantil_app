import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../models/location_point_model.dart';

class LocationWebSocketDataSource {
  final SecureStorageService _secureStorage;
  final Map<String, WebSocketChannel> _channels = {};

  LocationWebSocketDataSource(this._secureStorage);

  /// Conecta al WebSocket de ubicación en tiempo real para un niño específico.
  Stream<LocationPointModel> watchLocation(String childCode) async* {
    final token = await _secureStorage.getToken();
    final url = AppConfig.instance.getWebSocketUrl(childCode, token ?? '');
    
    // ignore: avoid_print
    print('[WS Parent] Intentando conectar a: $url');
    
    try {
      final channel = WebSocketChannel.connect(Uri.parse(url));
      _channels[childCode] = channel;
      // ignore: avoid_print
      print('[WS Parent] Conexión WebSocket inicializada para $childCode.');
    } catch (e) {
      // ignore: avoid_print
      print('[WS Parent Error] Error al conectar WebSocket para $childCode: $e');
      rethrow;
    }
    
    final channel = _channels[childCode];
    if (channel != null) {
      yield* channel.stream.map((event) {
        // ignore: avoid_print
        print('[WS Parent Data] Mensaje recibido para $childCode: $event');
        final decoded = jsonDecode(event.toString()) as Map<String, dynamic>;
        return LocationPointModel.fromJson(decoded);
      }).handleError((err) {
        // ignore: avoid_print
        print('[WS Parent Stream Error] Error en stream para $childCode: $err');
        throw err;
      });
    }
  }

  /// Cierra la conexión WebSocket.
  void disconnect(String childCode) {
    _channels[childCode]?.sink.close();
    _channels.remove(childCode);
  }
}
