import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/device_remote_datasource.dart';
import '../../data/repositories/device_repository_impl.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/usecases/register_fcm_token_usecase.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DeviceRepositoryImpl(DeviceRemoteDataSource(dioClient));
});

final registerFcmTokenUseCaseProvider = Provider<RegisterFcmTokenUseCase>((ref) {
  final repository = ref.watch(deviceRepositoryProvider);
  return RegisterFcmTokenUseCase(repository);
});
