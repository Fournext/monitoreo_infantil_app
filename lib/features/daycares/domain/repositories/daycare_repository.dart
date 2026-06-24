import '../entities/daycare.dart';

abstract class DaycareRepository {
  /// Obtiene la lista de guarderías que el tutor ya tiene vinculadas localmente.
  Future<List<Daycare>> getLinkedDaycares();

  /// Vincula una nueva guardería al dispositivo del tutor utilizando su código único.
  /// Lanza una excepción/fallo si no existe o si ya fue agregada.
  Future<Daycare> addDaycareByCode(String code);

  /// Obtiene los detalles de una guardería específica por su código.
  Future<Daycare?> getDaycareDetail(String code);
}
