import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/location_point_model.dart';

class LocationWebSocketDataSource {
  WebSocketChannel? _channel;

  /// Conecta al WebSocket de ubicación en tiempo real para un niño específico.
  Stream<LocationPointModel> watchLocation(String childCode) {
    // URL base de desarrollo
    final url = 'ws://localhost:8000/ws/children/$childCode/location';
    
    _channel = WebSocketChannel.connect(Uri.parse(url));
    
    return _channel!.stream.map((event) {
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
