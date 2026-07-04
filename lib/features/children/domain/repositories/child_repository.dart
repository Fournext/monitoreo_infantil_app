import '../entities/child.dart';

abstract class ChildRepository {
  /// Obtiene la lista de niños vinculados localmente por el tutor.
  Future<List<Child>> getLinkedChildren();

  /// Vincula un nuevo niño al tutor ingresando su código único y seleccionando su guardería vinculada.
  /// Lanza excepciones si el código es inválido o si el niño no pertenece a la guardería seleccionada.
  Future<Child> addChildByCode(String code, String daycareCode);

  /// Obtiene la lista de niños vinculados filtrada por guardería.
  Future<List<Child>> getChildrenByDaycare(String daycareCode);
}
