import '../../domain/entities/location_point.dart';

abstract class LocationRepository {
  /// Devuelve un Stream de actualizaciones de ubicación del niño.
  Stream<LocationPoint> watchChildLocation(String childCode, String daycareCode);

  /// Obtiene la última ubicación guardada del niño.
  Future<LocationPoint?> getLastKnownLocation(String childCode);
}
