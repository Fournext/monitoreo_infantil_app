import 'package:latlong2/latlong.dart';
import '../models/daycare_model.dart';

class DaycareMockDatasource {
  final List<DaycareModel> _availableDaycares = [
    DaycareModel(
      code: 'GUA-SCZ-001',
      name: 'Guardería Los Pinos',
      address: 'Santa Cruz de la Sierra, Av. Las Lomas #450',
      status: 'ACTIVE',
      area: [
        LatLng(-17.7830, -63.1815),
        LatLng(-17.7830, -63.1830),
        LatLng(-17.7840, -63.1830),
        LatLng(-17.7840, -63.1815),
        LatLng(-17.7830, -63.1815),
      ],
    ),
    DaycareModel(
      code: 'GUA-SCZ-002',
      name: 'Guardería Mi Segundo Hogar',
      address: 'Santa Cruz de la Sierra, Calle Los Claveles #120',
      status: 'ACTIVE',
      area: [
        LatLng(-17.7695, -63.1895),
        LatLng(-17.7695, -63.1910),
        LatLng(-17.7710, -63.1910),
        LatLng(-17.7710, -63.1895),
        LatLng(-17.7695, -63.1895),
      ],
    ),
    DaycareModel(
      code: 'GUA-SCZ-003',
      name: 'Kinder San Mateo',
      address: 'Santa Cruz de la Sierra, Barrio Equipetrol, Calle 5',
      status: 'ACTIVE',
      area: [
        LatLng(-17.7895, -63.1695),
        LatLng(-17.7895, -63.1710),
        LatLng(-17.7910, -63.1710),
        LatLng(-17.7910, -63.1695),
        LatLng(-17.7895, -63.1695),
      ],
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
