import '../models/child_model.dart';

class ChildMockDatasource {
  final List<ChildModel> _availableChildren = [
    ChildModel(
      id: '1',
      code: 'NIN-8F42K',
      daycareCode: 'GUA-SCZ-001',
      fullName: 'Mateo Vargas',
      age: 5,
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    ChildModel(
      id: '2',
      code: 'NIN-3P91A',
      daycareCode: 'GUA-SCZ-001',
      fullName: 'Luciana Rojas',
      age: 4,
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    ChildModel(
      id: '3',
      code: 'NIN-7M22B',
      daycareCode: 'GUA-SCZ-002',
      fullName: 'Diego Suárez',
      age: 3,
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 80)),
    ),
    ChildModel(
      id: '4',
      code: 'NIN-5T10C',
      daycareCode: 'GUA-SCZ-003',
      fullName: 'Camila Méndez',
      age: 5,
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 70)),
    ),
  ];

  /// Simula consultar al servidor si existe un niño con el código especificado
  Future<ChildModel?> getChildByCode(String code) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final normalizedCode = code.trim().toUpperCase();
    try {
      return _availableChildren.firstWhere(
        (element) => element.code == normalizedCode,
      );
    } catch (_) {
      return null;
    }
  }

  /// Retorna la lista de todos los niños del sistema simulado
  Future<List<ChildModel>> getAvailableChildren() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _availableChildren;
  }
}
