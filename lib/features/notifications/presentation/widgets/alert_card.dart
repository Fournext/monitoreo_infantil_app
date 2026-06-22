import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../domain/entities/alert_notification.dart';

class AlertCard extends StatelessWidget {
  final AlertNotification notification;
  final VoidCallback? onTap;

  const AlertCard({
    super.key,
    required this.notification,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final severityColor = _getSeverityColor(notification.severity);
    final severityIcon = _getSeverityIcon(notification.severity);
    final formattedDate = DateFormatter.format(notification.createdAt);

    return CustomCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Barra lateral del color de la severidad con el ícono
            Container(
              width: 55,
              decoration: BoxDecoration(
                color: severityColor.withOpacity(0.12),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
              child: Center(
                child: Icon(
                  severityIcon,
                  color: severityColor,
                  size: 26,
                ),
              ),
            ),
            
            // Contenido de la notificación
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontWeight: notification.status == 'NEW' 
                                  ? FontWeight.bold 
                                  : FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notification.message,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: notification.status == 'NEW' 
                            ? AppColors.textPrimary 
                            : AppColors.textSecondary,
                        fontWeight: notification.status == 'NEW'
                            ? FontWeight.w500
                            : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formattedDate,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color badgeColor;
    Color textColor;
    String text;

    switch (notification.status) {
      case 'NEW':
        badgeColor = AppColors.danger.withOpacity(0.1);
        textColor = AppColors.danger;
        text = 'Nueva';
        break;
      case 'READ':
        badgeColor = AppColors.textSecondary.withOpacity(0.1);
        textColor = AppColors.textSecondary;
        text = 'Vista';
        break;
      case 'RESOLVED':
        badgeColor = AppColors.success.withOpacity(0.1);
        textColor = AppColors.success;
        text = 'Resuelta';
        break;
      default:
        badgeColor = AppColors.border;
        textColor = AppColors.textSecondary;
        text = 'Desconocido';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 10,
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toUpperCase()) {
      case 'HIGH':
        return AppColors.danger;
      case 'WARNING':
        return AppColors.warning;
      case 'INFO':
      case 'SUCCESS':
        return AppColors.success;
      default:
        return AppColors.primary;
    }
  }

  IconData _getSeverityIcon(String severity) {
    switch (severity.toUpperCase()) {
      case 'HIGH':
        return Icons.warning_rounded;
      case 'WARNING':
        return Icons.notifications_active_rounded;
      case 'INFO':
      case 'SUCCESS':
        return Icons.check_circle_rounded;
      default:
        return Icons.info_rounded;
    }
  }
}
