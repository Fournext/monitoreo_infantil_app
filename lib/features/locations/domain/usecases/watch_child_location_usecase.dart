import '../../domain/entities/location_point.dart';
import '../../domain/repositories/location_repository.dart';

class WatchChildLocationUseCase {
  final LocationRepository _repository;

  WatchChildLocationUseCase(this._repository);

  Stream<LocationPoint> execute(String childCode, String daycareCode) {
    return _repository.watchChildLocation(childCode, daycareCode);
  }
}
