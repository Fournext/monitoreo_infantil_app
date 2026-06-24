import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/daycare_mock_datasource.dart';
import '../../data/repositories/daycare_repository_impl.dart';
import '../../domain/entities/daycare.dart';
import '../../domain/repositories/daycare_repository.dart';
import '../../domain/usecases/add_daycare_by_code_usecase.dart';
import '../../domain/usecases/get_daycare_detail_usecase.dart';
import '../../domain/usecases/get_daycares_usecase.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';

final daycareMockDatasourceProvider = Provider<DaycareMockDatasource>((ref) {
  return DaycareMockDatasource();
});

final daycareRepositoryProvider = Provider<DaycareRepository>((ref) {
  final localStorage = ref.watch(localStorageServiceProvider);
  final mockDatasource = ref.watch(daycareMockDatasourceProvider);
  return DaycareRepositoryImpl(localStorage, mockDatasource);
});

final getDaycaresUseCaseProvider = Provider<GetDaycaresUseCase>((ref) {
  final repository = ref.watch(daycareRepositoryProvider);
  return GetDaycaresUseCase(repository);
});

final addDaycareByCodeUseCaseProvider = Provider<AddDaycareByCodeUseCase>((ref) {
  final repository = ref.watch(daycareRepositoryProvider);
  return AddDaycareByCodeUseCase(repository);
});

final getDaycareDetailUseCaseProvider = Provider<GetDaycareDetailUseCase>((ref) {
  final repository = ref.watch(daycareRepositoryProvider);
  return GetDaycareDetailUseCase(repository);
});

class DaycareListNotifier extends StateNotifier<AsyncValue<List<Daycare>>> {
  final GetDaycaresUseCase _getDaycares;
  final AddDaycareByCodeUseCase _addDaycare;

  DaycareListNotifier({
    required GetDaycaresUseCase getDaycares,
    required AddDaycareByCodeUseCase addDaycare,
  })  : _getDaycares = getDaycares,
        _addDaycare = addDaycare,
        super(const AsyncValue.loading()) {
    loadDaycares();
  }

  Future<void> loadDaycares() async {
    state = const AsyncValue.loading();
    try {
      final list = await _getDaycares.execute();
      state = AsyncValue.data(list);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<Daycare> addDaycare(String code) async {
    try {
      final daycare = await _addDaycare.execute(code);
      final currentList = state.value ?? [];
      state = AsyncValue.data([...currentList, daycare]);
      return daycare;
    } catch (e) {
      rethrow;
    }
  }
}

final daycareListProvider = StateNotifierProvider<DaycareListNotifier, AsyncValue<List<Daycare>>>((ref) {
  final getDaycares = ref.watch(getDaycaresUseCaseProvider);
  final addDaycare = ref.watch(addDaycareByCodeUseCaseProvider);
  return DaycareListNotifier(getDaycares: getDaycares, addDaycare: addDaycare);
});
