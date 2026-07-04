import '../../domain/entities/child.dart';
import '../models/child_model.dart';

class ChildMockDatasource {
  final List<ChildModel> _availableChildren = [
    const ChildModel(
      childCode: 'NIN-8F42K',
      childName: 'Mateo Vargas',
      daycareCode: 'GUA-SCZ-001',
      daycareName: 'Guardería Los Pinos',
      age: 3,
      monitoringStatus: ChildMonitoringStatus.insideArea,
      hasActiveAlert: false,
    ),
    const ChildModel(
      childCode: 'NIN-3P91A',
      childName: 'Luciana Rojas',
      daycareCode: 'GUA-SCZ-001',
      daycareName: 'Guardería Los Pinos',
      age: 4,
      monitoringStatus: ChildMonitoringStatus.insideArea,
      hasActiveAlert: false,
    ),
    const ChildModel(
      childCode: 'NIN-7M22B',
      childName: 'Diego Suárez',
      daycareCode: 'GUA-SCZ-002',
      daycareName: 'Guardería Mi Segundo Hogar',
      age: 5,
      monitoringStatus: ChildMonitoringStatus.outsideArea,
      hasActiveAlert: true,
    ),
    const ChildModel(
      childCode: 'NIN-5T10C',
      childName: 'Camila Méndez',
      daycareCode: 'GUA-SCZ-003',
      age: 4,
      daycareName: 'Kinder San Mateo',
      monitoringStatus: ChildMonitoringStatus.noSignal,
      hasActiveAlert: false,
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
