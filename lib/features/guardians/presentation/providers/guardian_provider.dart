import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/domain/entities/guardian.dart';
import '../../../children/domain/entities/child.dart';
import '../../../daycares/domain/entities/daycare.dart';
import '../../data/datasources/guardian_remote_datasource.dart';
import '../../data/repositories/guardian_repository_impl.dart';
import '../../domain/repositories/guardian_repository.dart';
import '../../domain/usecases/get_my_children_usecase.dart';
import '../../domain/usecases/get_my_daycares_usecase.dart';
import '../../domain/usecases/get_my_profile_usecase.dart';
import '../../domain/usecases/get_my_monitoring_summary_usecase.dart';

final guardianRepositoryProvider = Provider<GuardianRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return GuardianRepositoryImpl(GuardianRemoteDataSource(dioClient));
});

final getMyProfileUseCaseProvider = Provider<GetMyProfileUseCase>((ref) {
  final repository = ref.watch(guardianRepositoryProvider);
  return GetMyProfileUseCase(repository);
});

final getMyDaycaresUseCaseProvider = Provider<GetMyDaycaresUseCase>((ref) {
  final repository = ref.watch(guardianRepositoryProvider);
  return GetMyDaycaresUseCase(repository);
});

final getMyChildrenUseCaseProvider = Provider<GetMyChildrenUseCase>((ref) {
  final repository = ref.watch(guardianRepositoryProvider);
  return GetMyChildrenUseCase(repository);
});

final getMyMonitoringSummaryUseCaseProvider = Provider<GetMyMonitoringSummaryUseCase>((ref) {
  final repository = ref.watch(guardianRepositoryProvider);
  return GetMyMonitoringSummaryUseCase(repository);
});

final myProfileProvider = FutureProvider<Guardian>((ref) async {
  final useCase = ref.watch(getMyProfileUseCaseProvider);
  return await useCase.execute();
});

final myDaycaresProvider = FutureProvider<List<Daycare>>((ref) async {
  final useCase = ref.watch(getMyDaycaresUseCaseProvider);
  return await useCase.execute();
});

final myChildrenProvider = FutureProvider<List<Child>>((ref) async {
  final useCase = ref.watch(getMyChildrenUseCaseProvider);
  return await useCase.execute();
});
