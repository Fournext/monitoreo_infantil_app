import 'dart:async';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_websocket_datasource.dart';
import '../models/location_point_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationWebSocketDataSource _webSocketDataSource;
  final DioClient _dioClient;

  LocationRepositoryImpl(this._webSocketDataSource, this._dioClient);

  @override
  Stream<LocationPoint> watchChildLocation(String childCode, String daycareCode) {
    // ignore: avoid_print
    print('[Repository] watchChildLocation iniciado para niño $childCode');
    final controller = StreamController<LocationPoint>();
    StreamSubscription? subscription;

    try {
      final wsStream = _webSocketDataSource.watchLocation(childCode);
      subscription = wsStream.listen(
        (data) {
          // ignore: avoid_print
          print('[Repository] Dato recibido de WS: ${data.childCode} (${data.latitude}, ${data.longitude})');
          if (!controller.isClosed) controller.add(data);
        },
        onError: (err) {
          // ignore: avoid_print
          print('[Repository Error] Error en stream de WS: $err');
          if (!controller.isClosed) controller.addError(err);
        },
        onDone: () {
          // ignore: avoid_print
          print('[Repository Done] Stream de WS completado.');
          if (!controller.isClosed) controller.close();
        },
      );
    } catch (e) {
      // ignore: avoid_print
      print('[Repository Exception] Excepción al suscribirse a WS: $e');
      controller.addError(e);
    }

    controller.onCancel = () {
      subscription?.cancel();
      _webSocketDataSource.disconnect(childCode);
      controller.close();
    };

    return controller.stream;
  }

  @override
  Future<LocationPoint?> getLastKnownLocation(String childCode) async {
    try {
      final response = await _dioClient.get(ApiRoutes.lastLocation(childCode));
      if (response.statusCode == 200) {
        return LocationPointModel.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // No hay ubicación previa registrada para este niño, es normal.
        return null;
      }
      rethrow;
    } catch (e) {
      return null;
    }
  }
}
