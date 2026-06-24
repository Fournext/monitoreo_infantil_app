import 'dart:async';
import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_mock_datasource.dart';
import '../datasources/location_websocket_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationWebSocketDataSource _webSocketDataSource;
  final LocationMockDataSource _mockDataSource;

  LocationRepositoryImpl(this._webSocketDataSource, this._mockDataSource);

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
    // Por el momento, retornamos null y dejamos que el stream provea la ubicación inicial.
    return null;
  }
}
