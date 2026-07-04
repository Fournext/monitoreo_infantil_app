import 'dart:async';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_routes.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_mock_datasource.dart';
import '../datasources/location_websocket_datasource.dart';
import '../models/location_point_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationWebSocketDataSource _webSocketDataSource;
  final LocationMockDataSource _mockDataSource;
  final DioClient _dioClient;

  LocationRepositoryImpl(this._webSocketDataSource, this._mockDataSource, this._dioClient);

  @override
  Stream<LocationPoint> watchChildLocation(String childCode, String daycareCode) {
    final controller = StreamController<LocationPoint>();
    StreamSubscription? subscription;
    bool usingMock = false;

    void connectMock() {
      if (usingMock || controller.isClosed) return;
      usingMock = true;
      
      subscription = _mockDataSource.watchLocation(childCode, daycareCode).listen(
        (data) {
          if (!controller.isClosed) controller.add(data);
        },
        onError: (err) {
          if (!controller.isClosed) controller.addError(err);
        },
        onDone: () {
          if (!controller.isClosed) controller.close();
        },
      );
    }

    try {
      final wsStream = _webSocketDataSource.watchLocation(childCode);
      subscription = wsStream.listen(
        (data) {
          if (!controller.isClosed) controller.add(data);
        },
        onError: (err) {
          // Si hay algún problema (ej. el puerto está cerrado), conmutamos al mock
          subscription?.cancel();
          _webSocketDataSource.disconnect();
          connectMock();
        },
        onDone: () {
          if (!controller.isClosed) controller.close();
        },
      );
    } catch (_) {
      connectMock();
    }

    controller.onCancel = () {
      subscription?.cancel();
      if (!usingMock) {
        _webSocketDataSource.disconnect();
      }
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
