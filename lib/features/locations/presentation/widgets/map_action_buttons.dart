import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class MapActionButtons extends StatelessWidget {
  final VoidCallback onRecenter;
  final VoidCallback onBack;

  const MapActionButtons({
    super.key,
    required this.onRecenter,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Botón Regresar
          FloatingActionButton.small(
            heroTag: 'map_back_btn',
            backgroundColor: Colors.white.withOpacity(0.95),
            foregroundColor: AppColors.textPrimary,
            elevation: 2,
            shape: const CircleBorder(),
            onPressed: onBack,
            child: const Icon(Icons.arrow_back_rounded, size: 20),
          ),
          
          // Botón Centrar Mapa
          FloatingActionButton.small(
            heroTag: 'map_recenter_btn',
            backgroundColor: AppColors.primary.withOpacity(0.95),
            foregroundColor: Colors.white,
            elevation: 2,
            shape: const CircleBorder(),
            onPressed: onRecenter,
            child: const Icon(Icons.my_location_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
