import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/repositories/guardian_repository.dart';
import '../../domain/usecases/get_my_monitoring_summary_usecase.dart';
import 'guardian_provider.dart';

class MonitoringSummaryNotifier extends StateNotifier<AsyncValue<MonitoringSummary>> {
  final GetMyMonitoringSummaryUseCase _useCase;

  MonitoringSummaryNotifier(this._useCase) : super(const AsyncValue.loading()) {
    refreshSummary();
  }

  Future<void> refreshSummary() async {
    state = const AsyncValue.loading();
    try {
      final summary = await _useCase.execute();
      state = AsyncValue.data(summary);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final monitoringSummaryProvider = StateNotifierProvider<
    MonitoringSummaryNotifier, AsyncValue<MonitoringSummary>>((ref) {
  final useCase = ref.watch(getMyMonitoringSummaryUseCaseProvider);
  return MonitoringSummaryNotifier(useCase);
});
