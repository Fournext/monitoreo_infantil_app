import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';

class GetLastChildLocationUseCase {
  final LocationRepository _repository;

  GetLastChildLocationUseCase(this._repository);

  Future<LocationPoint?> execute(String childCode) async {
    return await _repository.getLastKnownLocation(childCode);
  }
}
