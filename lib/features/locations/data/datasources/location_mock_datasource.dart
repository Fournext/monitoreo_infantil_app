import 'dart:async';
import '../models/location_point_model.dart';

class LocationMockDataSource {
  // Puntos de simulación por guardería
  final Map<String, List<Map<String, double>>> _routes = {
    'GUA-SCZ-001': [
      {'lat': -17.7833, 'lng': -63.1821}, // Dentro (Seguro)
      {'lat': -17.7835, 'lng': -63.1824}, // Dentro
      {'lat': -17.7838, 'lng': -63.1828}, // Dentro / Límite
      {'lat': -17.7842, 'lng': -63.1831}, // Fuera (Alerta!)
      {'lat': -17.7845, 'lng': -63.1835}, // Fuera (Alerta!)
      {'lat': -17.7833, 'lng': -63.1821}, // Dentro (Reconexión / Retorno)
    ],
    'GUA-SCZ-002': [
      {'lat': -17.7700, 'lng': -63.1900}, // Dentro
      {'lat': -17.7705, 'lng': -63.1905}, // Dentro
      {'lat': -17.7712, 'lng': -63.1912}, // Fuera
      {'lat': -17.7720, 'lng': -63.1920}, // Fuera
      {'lat': -17.7700, 'lng': -63.1900}, // Retorno
    ],
    'GUA-SCZ-003': [
      {'lat': -17.7900, 'lng': -63.1700}, // Dentro
      {'lat': -17.7905, 'lng': -63.1705}, // Dentro
      {'lat': -17.7915, 'lng': -63.1715}, // Fuera
      {'lat': -17.7925, 'lng': -63.1725}, // Fuera
      {'lat': -17.7900, 'lng': -63.1700}, // Retorno
    ]
  };

  /// Genera un Stream de ubicaciones simuladas para un niño.
  Stream<LocationPointModel> watchLocation(String childCode, String daycareCode) {
    final route = _routes[daycareCode.toUpperCase()] ?? _routes['GUA-SCZ-001']!;
    
    // Controlador de flujo para poder inyectar retrasos personalizados o saltar emisiones (pérdida de señal)
    final controller = StreamController<LocationPointModel>();
    int index = 0;
    Timer? timer;

    void emitNext() {
      if (controller.isClosed) return;

      final pointIndex = index % route.length;
      final point = route[pointIndex];

      // Simular pérdida de señal en el ciclo 4 de forma que no emita nada durante un intervalo largo
      final isSignalLossCycle = (index % 7) == 4;

      if (isSignalLossCycle) {
        // No emitimos nada en este ciclo (simula pérdida de señal de 8 segundos)
        index++;
        timer = Timer(const Duration(seconds: 4), emitNext);
        return;
      }

      // Determinar si el punto simulado está dentro del área
      bool isInside = true;
      if (daycareCode.toUpperCase() == 'GUA-SCZ-001') {
        isInside = pointIndex != 3 && pointIndex != 4;
      } else {
        isInside = pointIndex != 2 && pointIndex != 3;
      }

      final locPoint = LocationPointModel(
        childCode: childCode,
        childName: 'Niño en Monitoreo',
        daycareCode: daycareCode,
        daycareName: 'Guardería del Niño',
        latitude: point['lat']!,
        longitude: point['lng']!,
        accuracy: 8.5,
        isInsideArea: isInside,
        monitoringStatus: isInside ? 'INSIDE_AREA' : 'OUTSIDE_AREA',
        receivedAt: DateTime.now(),
      );

      controller.add(locPoint);
      index++;
      
      timer = Timer(const Duration(seconds: 4), emitNext);
    }

    // Iniciar emisión
    emitNext();

    controller.onCancel = () {
      timer?.cancel();
      controller.close();
    };

    return controller.stream;
  }
}
