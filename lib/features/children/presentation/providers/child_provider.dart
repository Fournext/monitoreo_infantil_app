import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/child_mock_datasource.dart';
import '../../data/repositories/child_repository_impl.dart';
import '../../domain/entities/child.dart';
import '../../domain/repositories/child_repository.dart';
import '../../domain/usecases/add_child_by_code_usecase.dart';
import '../../domain/usecases/get_children_by_daycare_usecase.dart';
import '../../domain/usecases/select_active_child_usecase.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../locations/presentation/providers/location_provider.dart';

final childMockDatasourceProvider = Provider<ChildMockDatasource>((ref) {
  return ChildMockDatasource();
});

final childRepositoryProvider = Provider<ChildRepository>((ref) {
  final localStorage = ref.watch(localStorageServiceProvider);
  final mockDatasource = ref.watch(childMockDatasourceProvider);
  return ChildRepositoryImpl(localStorage, mockDatasource);
});

final getChildrenByDaycareUseCaseProvider = Provider<GetChildrenByDaycareUseCase>((ref) {
  final repository = ref.watch(childRepositoryProvider);
  return GetChildrenByDaycareUseCase(repository);
});

final addChildByCodeUseCaseProvider = Provider<AddChildByCodeUseCase>((ref) {
  final repository = ref.watch(childRepositoryProvider);
  return AddChildByCodeUseCase(repository);
});

final selectActiveChildUseCaseProvider = Provider<SelectActiveChildUseCase>((ref) {
  final repository = ref.watch(childRepositoryProvider);
  return SelectActiveChildUseCase(repository);
});

// Notificador para la lista de niños vinculados
class ChildListNotifier extends StateNotifier<AsyncValue<List<Child>>> {
  final GetChildrenByDaycareUseCase _getChildrenUseCase;
  final AddChildByCodeUseCase _addChildUseCase;

  ChildListNotifier({
    required GetChildrenByDaycareUseCase getChildrenUseCase,
    required AddChildByCodeUseCase addChildUseCase,
  })  : _getChildrenUseCase = getChildrenUseCase,
        _addChildUseCase = addChildUseCase,
        super(const AsyncValue.loading()) {
    loadChildren();
  }

  Future<void> loadChildren() async {
    state = const AsyncValue.loading();
    try {
      final list = await _getChildrenUseCase.executeAll();
      state = AsyncValue.data(list);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<Child> addChild(String code, String daycareCode) async {
    try {
      final child = await _addChildUseCase.execute(code, daycareCode);
      final currentList = state.value ?? [];
      state = AsyncValue.data([...currentList, child]);
      return child;
    } catch (e) {
      rethrow;
    }
  }
}

final childListProvider = StateNotifierProvider<ChildListNotifier, AsyncValue<List<Child>>>((ref) {
  final getChildren = ref.watch(getChildrenByDaycareUseCaseProvider);
  final addChild = ref.watch(addChildByCodeUseCaseProvider);
  return ChildListNotifier(getChildrenUseCase: getChildren, addChildUseCase: addChild);
});

// Notificador para el niño activo
class ActiveChildNotifier extends StateNotifier<AsyncValue<Child?>> {
  final ChildRepository _repository;
  final SelectActiveChildUseCase _selectActiveUseCase;

  ActiveChildNotifier({
    required ChildRepository repository,
    required SelectActiveChildUseCase selectActiveUseCase,
  })  : _repository = repository,
        _selectActiveUseCase = selectActiveUseCase,
        super(const AsyncValue.loading()) {
    loadActiveChild();
  }

  Future<void> loadActiveChild() async {
    try {
      final active = await _repository.getActiveChild();
      state = AsyncValue.data(active);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> selectChild(String code) async {
    state = const AsyncValue.loading();
    try {
      await _selectActiveUseCase.execute(code);
      final active = await _repository.getActiveChild();
      state = AsyncValue.data(active);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  void clearActive() {
    state = const AsyncValue.data(null);
  }
}

final activeChildProvider = StateNotifierProvider<ActiveChildNotifier, AsyncValue<Child?>>((ref) {
  final repository = ref.watch(childRepositoryProvider);
  final selectActive = ref.watch(selectActiveChildUseCaseProvider);
  return ActiveChildNotifier(repository: repository, selectActiveUseCase: selectActive);
});

// Provee si un niño tiene alguna alerta activa (no leída)
final childHasActiveAlertProvider = Provider.family<bool, String>((ref, childCode) {
  final alertsAsync = ref.watch(notificationsByChildProvider(childCode));
  return alertsAsync.maybeWhen(
    data: (alerts) => alerts.any((alert) => alert.status == 'NEW'),
    orElse: () => false,
  );
});

// Provee un niño vinculando dinámicamente sus campos de monitoreo en tiempo real
final monitoredChildProvider = Provider.family<Child, Child>((ref, child) {
  final lastLocation = ref.watch(lastChildLocationProvider(child.code));
  final connectionStatus = ref.watch(webSocketStatusProvider(child.code));
  final hasAlert = ref.watch(childHasActiveAlertProvider(child.code));

  ChildMonitoringStatus status = ChildMonitoringStatus.unknown;
  if (connectionStatus == ConnectionStatus.noSignal) {
    status = ChildMonitoringStatus.noSignal;
  } else if (hasAlert) {
    status = ChildMonitoringStatus.outsideArea;
  } else if (lastLocation != null) {
    status = lastLocation.isInsideArea 
        ? ChildMonitoringStatus.insideArea 
        : ChildMonitoringStatus.outsideArea;
  }

  return child.copyWith(
    lastKnownLocation: lastLocation,
    monitoringStatus: status,
    lastLocationAt: lastLocation?.receivedAt,
    hasActiveAlert: hasAlert,
  );
});

// Provee la lista completa de niños con sus datos de monitoreo en tiempo real
final monitoredChildrenProvider = Provider<AsyncValue<List<Child>>>((ref) {
  final childrenAsync = ref.watch(childListProvider);
  return childrenAsync.whenData((list) {
    return list.map((child) {
      return ref.watch(monitoredChildProvider(child));
    }).toList();
  });
});
