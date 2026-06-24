import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../daycares/presentation/providers/daycare_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../notifications/presentation/widgets/alert_card.dart';
import '../providers/child_provider.dart';

class ChildDetailScreen extends ConsumerWidget {
  final String childCode;

  const ChildDetailScreen({
    super.key,
    required this.childCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenListAsync = ref.watch(childListProvider);
    final daycareListAsync = ref.watch(daycareListProvider);
    final activeChildAsync = ref.watch(activeChildProvider);

    return childrenListAsync.when(
      data: (children) {
        // Buscar el niño
        final child = children.firstWhere(
          (element) => element.code == childCode,
          orElse: () => throw Exception('Niño no encontrado'),
        );

        // Buscar guardería del niño
        final daycare = daycareListAsync.maybeWhen(
          data: (daycares) => daycares.where((d) => d.code == child.daycareCode).firstOrNull,
          orElse: () => null,
        );
        final String daycareName = daycare?.name ?? child.daycareCode;

        // Validar si es el niño activo
        final isActive = activeChildAsync.maybeWhen(
          data: (active) => active?.code == child.code,
          orElse: () => false,
        );

        // Obtener alertas filtradas por este niño
        final alertsAsync = ref.watch(notificationsByChildProvider(child.code));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle del Niño'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabecera Ficha Niño
                CustomCard(
                  borderSide: isActive 
                      ? const BorderSide(color: AppColors.primary, width: 2) 
                      : const BorderSide(color: AppColors.border, width: 1),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isActive 
                              ? AppColors.primary.withOpacity(0.12) 
                              : AppColors.textSecondary.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.face_rounded, 
                          color: isActive ? AppColors.primary : AppColors.textSecondary, 
                          size: 40,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              child.fullName,
                              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Código: ${child.code}',
                              style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Información Detallada
                const Text(
                  'Datos Generales',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 8),
                CustomCard(
                  child: Column(
                    children: [
                      _buildDetailRow(Icons.cake_rounded, 'Edad', '${child.age} años'),
                      const Divider(height: 24, color: AppColors.border),
                      _buildDetailRow(Icons.home_work_rounded, 'Guardería', daycareName),
                      const Divider(height: 24, color: AppColors.border),
                      _buildDetailRow(
                        Icons.radar_rounded, 
                        'Estado de Monitoreo', 
                        isActive ? 'Activo en pantalla principal' : 'En segundo plano',
                        valueColor: isActive ? AppColors.success : AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Historial de Alertas del Niño
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Alertas Recientes',
                      style: AppTextStyles.titleMedium,
                    ),
                    TextButton(
                      onPressed: () {
                        context.push('/history?childCode=$childCode');
                      },
                      child: const Text('Ver Todo', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                alertsAsync.when(
                  data: (alertsList) {
                    if (alertsList.isEmpty) {
                      return const CustomCard(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'Sin alertas registradas para este niño.',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      );
                    }

                    // Tomar las últimas 3 alertas
                    final recentAlerts = alertsList.take(3).toList();

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recentAlerts.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final alert = recentAlerts[index];
                        return AlertCard(
                          notification: alert,
                          onTap: () {
                            context.push('/detail/${alert.alertId}');
                          },
                        );
                      },
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, _) => Text('Error al cargar alertas: $err'),
                ),

                const SizedBox(height: 36),

                // Acciones
                if (!isActive) ...[
                  CustomButton(
                    text: 'Activar para Monitoreo Principal',
                    icon: Icons.play_circle_filled_rounded,
                    backgroundColor: AppColors.success,
                    onPressed: () {
                      ref.read(activeChildProvider.notifier).selectChild(child.code);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Monitoreo activo enfocado en ${child.fullName}'),
                          backgroundColor: AppColors.success,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomButton(
                  text: 'Volver a la Lista',
                  backgroundColor: AppColors.primary.withOpacity(0.08),
                  textColor: AppColors.primary,
                  onPressed: () {
                    context.pop();
                  },
                ),
              ],
            ),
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
              'No se pudo encontrar el niño vinculado.',
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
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
            ],
          ),
        ),
      ],
    );
  }
}
