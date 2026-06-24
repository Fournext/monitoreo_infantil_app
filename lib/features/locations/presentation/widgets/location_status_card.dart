import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/location_point.dart';
import '../providers/location_provider.dart';

class LocationStatusCard extends StatelessWidget {
  final String childName;
  final String daycareName;
  final LocationPoint? location;
  final ConnectionStatus status;
  final String? alertMessage;

  const LocationStatusCard({
    super.key,
    required this.childName,
    required this.daycareName,
    required this.location,
    required this.status,
    this.alertMessage,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (alertMessage != null || (location != null && !location!.isInsideArea)) {
      statusColor = AppColors.danger;
      statusLabel = 'FUERA DEL ÁREA';
      statusIcon = Icons.warning_rounded;
    } else {
      switch (status) {
        case ConnectionStatus.connected:
          statusColor = AppColors.success;
          statusLabel = 'DENTRO DEL ÁREA';
          statusIcon = Icons.check_circle_rounded;
          break;
        case ConnectionStatus.mock:
          statusColor = AppColors.success;
          statusLabel = 'DENTRO DEL ÁREA (SIMULADO)';
          statusIcon = Icons.wifi_rounded;
          break;
        case ConnectionStatus.noSignal:
          statusColor = Colors.grey;
          statusLabel = 'SIN SEÑAL';
          statusIcon = Icons.wifi_off_rounded;
          break;
        case ConnectionStatus.reconnecting:
          statusColor = Colors.orange;
          statusLabel = 'RECONECTANDO...';
          statusIcon = Icons.sync_rounded;
          break;
      }
    }

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      childName,
                      style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      daycareName,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Divider(height: 24, color: AppColors.border),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.gps_fixed_rounded, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    location != null 
                        ? 'Precisión GPS: ${location!.accuracy.toStringAsFixed(1)}m'
                        : 'Precisión GPS: --',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    location != null
                        ? 'Actualizado: ${DateFormatter.formatTime(location!.receivedAt)}'
                        : 'Actualizado: --',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),

          if (alertMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detalle de la alerta activa:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          alertMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
