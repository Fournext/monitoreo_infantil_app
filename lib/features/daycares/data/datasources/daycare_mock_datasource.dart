import '../models/daycare_model.dart';

class DaycareMockDatasource {
  final List<DaycareModel> _availableDaycares = [
    DaycareModel(
      id: '1',
      code: 'GUA-SCZ-001',
      name: 'Guardería Los Pinos',
      address: 'Santa Cruz de la Sierra, Av. Las Lomas #450',
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 100)),
    ),
    DaycareModel(
      id: '2',
      code: 'GUA-SCZ-002',
      name: 'Guardería Mi Segundo Hogar',
      address: 'Santa Cruz de la Sierra, Calle Los Claveles #120',
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 90)),
    ),
    DaycareModel(
      id: '3',
      code: 'GUA-SCZ-003',
      name: 'Kinder San Mateo',
      address: 'Santa Cruz de la Sierra, Barrio Equipetrol, Calle 5',
      status: 'ACTIVE',
      createdAt: DateTime.now().subtract(const Duration(days: 80)),
    ),
  ];

  /// Simula consultar al servidor si existe una guardería con el código proporcionado
  Future<DaycareModel?> getDaycareByCode(String code) async {
    await Future.delayed(const Duration(milliseconds: 500)); // Delay para simular latencia
    final normalizedCode = code.trim().toUpperCase();
    try {
      return _availableDaycares.firstWhere(
        (element) => element.code == normalizedCode,
      );
    } catch (_) {
      return null;
    }
  }

  /// Retorna todas las guarderías del sistema simulado
  Future<List<DaycareModel>> getAvailableDaycares() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _availableDaycares;
  }
}
