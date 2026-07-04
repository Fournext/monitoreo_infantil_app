import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../domain/entities/alert_notification.dart';
import '../providers/notification_provider.dart';
import '../widgets/alert_card.dart';

class NotificationHistoryScreen extends ConsumerWidget {
  final String? daycareCode;
  final String? childCode;

  const NotificationHistoryScreen({
    super.key,
    this.daycareCode,
    this.childCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<AlertNotification>> historyAsync;
    final String titleText;
    
    // Determinar qué proveedor usar según los filtros proporcionados
    if (childCode != null && childCode!.isNotEmpty) {
      historyAsync = ref.watch(notificationsByChildProvider(childCode!));
      titleText = 'Alertas del Niño';
    } else if (daycareCode != null && daycareCode!.isNotEmpty) {
      historyAsync = ref.watch(notificationsByDaycareProvider(daycareCode!));
      titleText = 'Alertas de Guardería';
    } else {
      historyAsync = ref.watch(notificationHistoryProvider);
      titleText = 'Historial de Alertas';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(titleText),
        actions: [
          // Solo permitir limpiar historial si estamos viendo el listado completo sin filtros
          if (childCode == null && daycareCode == null)
            historyAsync.maybeWhen(
              data: (list) => list.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.danger),
                      tooltip: 'Limpiar historial',
                      onPressed: () => _showClearConfirmationDialog(context, ref),
                    )
                  : const SizedBox.shrink(),
              orElse: () => const SizedBox.shrink(),
            ),
        ],
      ),
      body: historyAsync.when(
        data: (notifications) {
          if (notifications.isEmpty) {
            return const EmptyStateWidget(
              title: 'Sin alertas registradas',
              description: 'No se encontraron alertas registradas para este filtro.',
              icon: Icons.notifications_off_rounded,
            );
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.read(notificationHistoryProvider.notifier).loadNotifications(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return AlertCard(
                  notification: notification,
                  onTap: () {
                    context.push('/notifications/${notification.alertCode}');
                  },
                );
              },
            ),
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando alertas...'),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error al cargar el historial: $error',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  void _showClearConfirmationDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '¿Limpiar historial?',
            style: AppTextStyles.titleLarge,
          ),
          content: const Text(
            'Esta acción eliminará todas las alertas registradas en este dispositivo. No se puede deshacer.',
            style: AppTextStyles.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancelar',
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(notificationHistoryProvider.notifier).clearHistory();
                Navigator.of(context).pop();
              },
              child: Text(
                'Eliminar todo',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.danger,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
