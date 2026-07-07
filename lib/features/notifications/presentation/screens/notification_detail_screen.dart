import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../providers/notification_provider.dart';

class NotificationDetailScreen extends ConsumerStatefulWidget {
  final String alertId;

  const NotificationDetailScreen({
    super.key,
    required this.alertId,
  });

  @override
  ConsumerState<NotificationDetailScreen> createState() => _NotificationDetailScreenState();
}

class _NotificationDetailScreenState extends ConsumerState<NotificationDetailScreen> {
  bool _triedReload = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkAndFetchAlert();
  }

  void _checkAndFetchAlert() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final history = ref.read(notificationHistoryProvider);
      bool found = false;
      history.whenData((list) {
        if (list.any((e) => e.id == widget.alertId || e.alertCode == widget.alertId)) {
          found = true;
        }
      });

      if (!found) {
        setState(() {
          _isLoading = true;
        });
        try {
          await ref.read(notificationHistoryProvider.notifier).loadNotifications();
        } catch (e) {
          debugPrint('Error al recargar alertas: $e');
        } finally {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _triedReload = true;
            });
          }
        }
      }

      // Marcar automáticamente como leída al abrir los detalles
      if (mounted) {
        try {
          await ref.read(notificationHistoryProvider.notifier).markAsRead(widget.alertId);
        } catch (e) {
          debugPrint('Error al marcar alerta como leída: $e');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(notificationHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de la Alerta'),
      ),
      body: historyAsync.when(
        data: (list) {
          final alertIndex = list.indexWhere(
            (element) => element.id == widget.alertId || element.alertCode == widget.alertId,
          );

          if (alertIndex == -1) {
            if (_isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_triedReload) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline_rounded, size: 64, color: AppColors.danger),
                      const SizedBox(height: 16),
                      Text(
                        'No se pudo encontrar la alerta en el dispositivo.',
                        style: AppTextStyles.bodyLarge.copyWith(color: AppColors.danger),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        text: 'Volver',
                        onPressed: () => context.pop(),
                      ),
                    ],
                  ),
                ),
              );
            }
            return const Center(child: CircularProgressIndicator());
          }

          final alert = list[alertIndex];

          final severityColor = _getSeverityColor(alert.severity);
          final severityIcon = _getSeverityIcon(alert.severity);
          final formattedDate = DateFormatter.format(alert.createdAt);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Encabezado de alerta con icono
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: severityColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: severityColor.withOpacity(0.2), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: severityColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          severityIcon,
                          color: severityColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.title,
                              style: AppTextStyles.titleLarge.copyWith(
                                color: severityColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formattedDate,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Mensaje detallado
                const Text(
                  'Descripción de la Alerta',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 8),
                CustomCard(
                  child: Text(
                    alert.message,
                    style: AppTextStyles.bodyLarge.copyWith(height: 1.4),
                  ),
                ),
                const SizedBox(height: 24),

                // Tarjeta de información del Niño y la Guardería
                const Text(
                  'Información de Monitoreo',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 8),
                CustomCard(
                  child: Column(
                    children: [
                      _buildInfoRow(
                        icon: Icons.face_rounded,
                        label: 'Niño',
                        value: alert.childName,
                        subtitle: 'Código: ${alert.childCode}',
                      ),
                      const Divider(height: 24, color: AppColors.border),
                      _buildInfoRow(
                        icon: Icons.home_work_rounded,
                        label: 'Guardería',
                        value: alert.daycareName,
                        subtitle: 'Código: ${alert.daycareCode}',
                      ),
                      const Divider(height: 24, color: AppColors.border),
                      _buildInfoRow(
                        icon: Icons.verified_user_rounded,
                        label: 'Estado de Alerta',
                        value: _getStatusLabel(alert.status),
                        subtitle: 'Tipo: ${alert.alertType}',
                        valueColor: _getStatusColor(alert.status),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                CustomButton(
                  text: 'Ver ubicación en tiempo real',
                  icon: Icons.map_rounded,
                  backgroundColor: AppColors.primary,
                  textColor: Colors.white,
                  onPressed: () {
                    final uri = Uri(
                      path: '/children/${alert.childCode}/live-map',
                      queryParameters: {
                        'daycareCode': alert.daycareCode,
                        'childName': alert.childName,
                        'daycareName': alert.daycareName,
                        'alertMessage': alert.message,
                      },
                    );
                    context.push(uri.toString());
                  },
                ),

                // Nota de Privacidad
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.textSecondary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.privacy_tip_outlined, size: 20, color: AppColors.textSecondary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Por razones de seguridad y privacidad, las coordenadas GPS exactas solo son procesadas internamente por el sistema.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                // Botones de acción
                if (alert.status == 'NEW') ...[
                  CustomButton(
                    text: 'Marcar como Resuelta',
                    icon: Icons.check_circle_outline_rounded,
                    backgroundColor: AppColors.success,
                    onPressed: () {
                      ref.read(notificationHistoryProvider.notifier).markAsResolved(widget.alertId);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomButton(
                  text: 'Entendido',
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  textColor: AppColors.primary,
                  onPressed: () {
                    context.pop();
                  },
                ),
              ],
            ),
          );
        },
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Scaffold(
          appBar: AppBar(title: const Text('Error')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'No se pudo encontrar la alerta en el dispositivo.',
                style: AppTextStyles.bodyLarge.copyWith(color: AppColors.danger),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required String subtitle,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor ?? AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
      ],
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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'NEW':
        return 'Pendiente';
      case 'READ':
        return 'Vista / Leída';
      case 'RESOLVED':
        return 'Resuelta';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'NEW':
        return AppColors.danger;
      case 'READ':
        return AppColors.textSecondary;
      case 'RESOLVED':
        return AppColors.success;
      default:
        return AppColors.textPrimary;
    }
  }
}
