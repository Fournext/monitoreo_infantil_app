import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../daycares/presentation/providers/daycare_provider.dart';
import '../providers/location_provider.dart';
import '../widgets/child_map_marker.dart';
import '../widgets/location_status_card.dart';
import '../widgets/map_action_buttons.dart';

class ChildLiveMapScreen extends ConsumerStatefulWidget {
  final String childCode;
  final String daycareCode;
  final String childName;
  final String daycareName;
  final String? alertMessage;

  const ChildLiveMapScreen({
    super.key,
    required this.childCode,
    required this.daycareCode,
    required this.childName,
    required this.daycareName,
    this.alertMessage,
  });

  @override
  ConsumerState<ChildLiveMapScreen> createState() => _ChildLiveMapScreenState();
}

class _ChildLiveMapScreenState extends ConsumerState<ChildLiveMapScreen> {
  final MapController _mapController = MapController();
  bool _hasCentered = false;

  void _recenter(double lat, double lng) {
    _mapController.move(LatLng(lat, lng), 16.5);
  }

  @override
  Widget build(BuildContext context) {
    // Escuchar el flujo de ubicación en tiempo real
    final locationAsync = ref.watch(
      childLocationStreamProvider(widget.childCode),
    );
    final restLocationAsync = ref.watch(
      lastKnownLocationRESTProvider(widget.childCode),
    );
    final status = ref.watch(webSocketStatusProvider(widget.childCode));

    // Obtener la guardería asociada para dibujar su geocerca
    final daycaresAsync = ref.watch(daycareListProvider);
    final daycare = daycaresAsync.maybeWhen(
      data: (list) {
        try {
          return list.firstWhere(
            (d) => d.code.toUpperCase() == widget.daycareCode.toUpperCase(),
          );
        } catch (_) {
          return null;
        }
      },
      orElse: () => null,
    );

    // Obtener la última ubicación de forma reactiva, con fallback a REST
    final lastLocation = locationAsync.maybeWhen(
      data: (loc) => loc,
      orElse: () =>
          restLocationAsync.maybeWhen(data: (loc) => loc, orElse: () => null),
    );

    // Centrar automáticamente en la primera emisión de coordenadas
    if (lastLocation != null && !_hasCentered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _recenter(lastLocation.latitude, lastLocation.longitude);
          setState(() {
            _hasCentered = true;
          });
        }
      });
    }

    // Iniciales para el avatar
    final initials = widget.childName
        .trim()
        .split(' ')
        .map((e) => e[0].toUpperCase())
        .take(2)
        .join();

    // Determinar si hay alerta activa
    final hasAlert =
        widget.alertMessage != null ||
        (lastLocation != null && !lastLocation.isInsideArea);

    return Scaffold(
      body: Stack(
        children: [
          // Mapa
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(
                -17.7833,
                -63.1821,
              ), // Santa Cruz fallback
              initialZoom: 16.0,
              maxZoom: 19.0,
              minZoom: 10.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.monitoreo_infantil_app',
              ),
              if (daycare?.area != null && daycare!.area!.isNotEmpty)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: daycare.area!,
                      color: AppColors.success.withOpacity(0.12),
                      borderColor: AppColors.success.withOpacity(0.6),
                      borderStrokeWidth: 2.5,
                      isFilled: true,
                    ),
                  ],
                ),
              if (lastLocation != null) ...[
                // Círculo de Precisión GPS (accuracy)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: LatLng(
                        lastLocation.latitude,
                        lastLocation.longitude,
                      ),
                      color: (hasAlert ? AppColors.danger : AppColors.primary)
                          .withOpacity(0.12),
                      borderStrokeWidth: 1.5,
                      borderColor: hasAlert
                          ? AppColors.danger
                          : AppColors.primary,
                      radius: lastLocation.accuracy,
                      useRadiusInMeter: true,
                    ),
                  ],
                ),
                // Marcador del niño
                MarkerLayer(
                  markers: [
                    Marker(
                      point: LatLng(
                        lastLocation.latitude,
                        lastLocation.longitude,
                      ),
                      width: 60,
                      height: 60,
                      child: ChildMapMarker(
                        initials: initials,
                        hasAlert: hasAlert,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),

          // Botones superiores de Control Overlay
          MapActionButtons(
            onBack: () => Navigator.of(context).pop(),
            onRecenter: () {
              if (lastLocation != null) {
                _recenter(lastLocation.latitude, lastLocation.longitude);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Esperando señal GPS...'),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
          ),

          // Cargando Inicial
          if (lastLocation == null)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: Card(
                    margin: EdgeInsets.all(32),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text(
                            'Conectando con el GPS del rastreador...',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // Panel de Información Inferior
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: LocationStatusCard(
              childName: widget.childName,
              daycareName: widget.daycareName,
              location: lastLocation,
              status: status,
              alertMessage: widget.alertMessage,
            ),
          ),
        ],
      ),
    );
  }
}
