import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../children/domain/entities/child.dart';
import '../../../daycares/domain/entities/daycare.dart';

class MonitoredChildCard extends StatelessWidget {
  final Child child;
  final Daycare daycare;
  final VoidCallback onViewLocation;
  final VoidCallback onViewDetails;

  const MonitoredChildCard({
    super.key,
    required this.child,
    required this.daycare,
    required this.onViewLocation,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    // Definir colores y badges basados en el estado de monitoreo
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (child.hasActiveAlert) {
      statusColor = AppColors.danger;
      statusText = 'Alerta Activa: Fuera de Área';
      statusIcon = Icons.warning_rounded;
    } else {
      switch (child.monitoringStatus) {
        case ChildMonitoringStatus.insideArea:
          statusColor = AppColors.success;
          statusText = 'Dentro del Área';
          statusIcon = Icons.check_circle_rounded;
          break;
        case ChildMonitoringStatus.outsideArea:
          statusColor = AppColors.danger;
          statusText = 'Fuera del Área';
          statusIcon = Icons.error_rounded;
          break;
        case ChildMonitoringStatus.noSignal:
          statusColor = Colors.grey;
          statusText = 'Sin Señal';
          statusIcon = Icons.wifi_off_rounded;
          break;
        case ChildMonitoringStatus.unknown:
          statusColor = Colors.blueGrey;
          statusText = 'Desconocido';
          statusIcon = Icons.help_outline_rounded;
          break;
      }
    }

    final cardBorder = child.hasActiveAlert
        ? BorderSide(color: AppColors.danger, width: 2.0)
        : BorderSide(color: AppColors.border, width: 1.0);

    final cardBgColor = child.hasActiveAlert
        ? AppColors.danger.withOpacity(0.04)
        : Colors.white;

    return CustomCard(
      onTap: onViewDetails,
      borderSide: cardBorder,
      backgroundColor: cardBgColor,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Cabecera: Avatar + Nombre + Estado
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    child.fullName.trim().split(' ').map((e) => e[0].toUpperCase()).take(2).join(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              // Detalles
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.fullName,
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Código: ${child.code}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Badge de Alerta o Estado
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      statusText.split(':').last.trim(),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const Divider(height: 16, color: AppColors.border),
          
          // Información de Guardería y última hora
          Row(
            children: [
              const Icon(Icons.home_work_rounded, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${daycare.name} (${daycare.code})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.access_time_rounded, size: 15, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                child.lastLocationAt != null
                    ? 'Actualizado: ${DateFormatter.formatTime(child.lastLocationAt!)}'
                    : 'Actualizado: Sin registros',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Botón de Acción
          SizedBox(
            width: double.infinity,
            child: CustomButton(
              text: child.hasActiveAlert ? 'Ver Alerta de Ubicación' : 'Ver Ubicación',
              icon: Icons.map_rounded,
              backgroundColor: child.hasActiveAlert ? AppColors.danger : AppColors.primary,
              textColor: Colors.white,
              onPressed: onViewLocation,
            ),
          ),
        ],
      ),
    );
  }
}
