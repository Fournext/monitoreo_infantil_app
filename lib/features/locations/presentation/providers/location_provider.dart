import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/location_mock_datasource.dart';
import '../../data/datasources/location_websocket_datasource.dart';
import '../../data/repositories/location_repository_impl.dart';
import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/usecases/get_last_child_location_usecase.dart';
import '../../domain/usecases/watch_child_location_usecase.dart';
import '../../../children/presentation/providers/child_provider.dart';

final locationWebSocketDataSourceProvider = Provider<LocationWebSocketDataSource>((ref) {
  return LocationWebSocketDataSource();
});

final locationMockDataSourceProvider = Provider<LocationMockDataSource>((ref) {
  return LocationMockDataSource();
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  final wsSource = ref.watch(locationWebSocketDataSourceProvider);
  final mockSource = ref.watch(locationMockDataSourceProvider);
  return LocationRepositoryImpl(wsSource, mockSource);
});

final getLastChildLocationUseCaseProvider = Provider<GetLastChildLocationUseCase>((ref) {
  final repository = ref.watch(locationRepositoryProvider);
  return GetLastChildLocationUseCase(repository);
});

final watchChildLocationUseCaseProvider = Provider<WatchChildLocationUseCase>((ref) {
  final repository = ref.watch(locationRepositoryProvider);
  return WatchChildLocationUseCase(repository);
});

/// Provee el Stream de ubicaciones en tiempo real para un niño específico.
/// Resuelve automáticamente el código de guardería buscando en la lista de vinculados.
final childLocationStreamProvider = StreamProvider.family<LocationPoint, String>((ref, childCode) {
  final childListAsync = ref.watch(childListProvider);
  
  // Buscar el niño para obtener su daycareCode
  final child = childListAsync.maybeWhen(
    data: (list) {
      try {
        return list.firstWhere((c) => c.code == childCode);
      } catch (_) {
        return null;
      }
    },
    orElse: () => null,
  );
  
  if (child == null) {
    return const Stream.empty();
  }

  final useCase = ref.watch(watchChildLocationUseCaseProvider);
  return useCase.execute(childCode, child.daycareCode);
});

/// Provee la última ubicación conocida del niño derivada del stream de telemetría.
final lastChildLocationProvider = Provider.family<LocationPoint?, String>((ref, childCode) {
  final streamAsync = ref.watch(childLocationStreamProvider(childCode));
  return streamAsync.maybeWhen(
    data: (loc) => loc,
    orElse: () => null,
  );
});

enum ConnectionStatus {
  connected('Conectado'),
  reconnecting('Reconectando...'),
  noSignal('Sin señal'),
  mock('Simulado');

  final String label;
  const ConnectionStatus(this.label);
}

/// Provee el estado de conexión del WebSocket/Mock en base al flujo del Stream.
final webSocketStatusProvider = Provider.family<ConnectionStatus, String>((ref, childCode) {
  final streamAsync = ref.watch(childLocationStreamProvider(childCode));
  return streamAsync.when(
    data: (loc) {
      if (loc.accuracy >= 100.0) {
        return ConnectionStatus.noSignal;
      }
      if (loc.id.startsWith('LOC-MOCK')) {
        return ConnectionStatus.mock;
      }
      return ConnectionStatus.connected;
    },
    error: (err, _) => ConnectionStatus.reconnecting,
    loading: () => ConnectionStatus.reconnecting,
  );
});
