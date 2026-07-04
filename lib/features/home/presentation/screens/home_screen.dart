import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../children/domain/entities/child.dart';
import '../../../children/presentation/providers/child_provider.dart';
import '../../../guardians/presentation/providers/monitoring_summary_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../notifications/domain/entities/alert_notification.dart';
import '../../../notifications/presentation/widgets/alert_card.dart';
import '../widgets/monitored_child_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monitoringSummaryProvider);
    final alertHistoryAsync = ref.watch(notificationHistoryProvider);
    final authState = ref.watch(authStateProvider);

    final guardianName = authState.guardian?.fullName ?? 'Cargando...';
    final guardianCode = authState.guardian?.code ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoreo Georreferencial'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Configuración',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(monitoringSummaryProvider);
          ref.invalidate(notificationHistoryProvider);
        },
        child: summaryAsync.when(
          data: (summary) {
            if (summary.totalChildren == 0) {
              return EmptyStateWidget(
                title: 'Aún no tienes niños vinculados',
                description: 'La guardería es responsable de registrar tu vinculación. Por favor, ponte en contacto con la administración de la guardería.',
                icon: Icons.face_rounded,
                buttonText: 'Actualizar',
                onButtonPressed: () {
                  ref.read(monitoringSummaryProvider.notifier).refreshSummary();
                },
              );
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Encabezado de bienvenida
                  _buildWelcomeHeader(guardianName, guardianCode),
                  const SizedBox(height: 20),

                  // Resumen de Métricas
                  _buildSummarySection(summary.totalChildren, summary.totalDaycares, summary.activeAlerts),
                  const SizedBox(height: 24),

                  // Carrusel de Niños Monitoreados
                  const Text(
                    'Niños Monitoreados',
                    style: AppTextStyles.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  _buildChildrenCarousel(context, summary.children, ref),
                  const SizedBox(height: 24),

                  // Últimas Alertas
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Alertas Recientes',
                        style: AppTextStyles.titleMedium,
                      ),
                      TextButton(
                        onPressed: () => context.push('/notifications'),
                        child: const Text(
                          'Ver Historial',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildRecentAlertsSection(context, alertHistoryAsync),
                  const SizedBox(height: 24),

                  // Panel de Accesos Rápidos
                  const Text(
                    'Accesos Rápidos',
                    style: AppTextStyles.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  _buildQuickActionsGrid(context, ref),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
          loading: () => const LoadingWidget(message: 'Cargando resumen de monitoreo...'),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Error al cargar el resumen: $e',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.read(monitoringSummaryProvider.notifier).refreshSummary(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(String name, String code) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monitoreo infantil',
          style: AppTextStyles.headingLarge.copyWith(color: AppColors.primary, fontSize: 26),
        ),
        const SizedBox(height: 4),
        Text(
          'Tutor: $name ($code)',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSummarySection(int childrenCount, int daycaresCount, int activeAlertsCount) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricCard(
            icon: Icons.face_rounded,
            value: '$childrenCount',
            label: childrenCount == 1 ? 'Niño' : 'Niños',
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            icon: Icons.home_work_rounded,
            value: '$daycaresCount',
            label: daycaresCount == 1 ? 'Guardería' : 'Guarderías',
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricCard(
            icon: Icons.warning_rounded,
            value: '$activeAlertsCount',
            label: activeAlertsCount == 1 ? 'Alerta Activa' : 'Alertas Activas',
            color: AppColors.danger,
            isAlert: activeAlertsCount > 0,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    bool isAlert = false,
  }) {
    final bgColor = isAlert ? AppColors.danger.withOpacity(0.08) : Colors.white;
    final borderColor = isAlert ? AppColors.danger.withOpacity(0.3) : AppColors.border;

    return CustomCard(
      backgroundColor: bgColor,
      borderSide: BorderSide(color: borderColor, width: 1),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: isAlert ? AppColors.danger : color, size: 24),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isAlert ? AppColors.danger : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChildrenCarousel(BuildContext context, List<Child> children, WidgetRef ref) {
    return SizedBox(
      height: 235,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        itemCount: children.length,
        itemBuilder: (context, index) {
          final child = children[index];
          // Reactivamente envolver al niño con WebSocket y Alertas locales
          final reactiveChild = ref.watch(monitoredChildProvider(child));

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: MonitoredChildCard(
              child: reactiveChild,
              onViewLocation: () {
                final uri = Uri(
                  path: '/children/${reactiveChild.childCode}/live-map',
                  queryParameters: {
                    'daycareCode': reactiveChild.daycareCode,
                    'childName': reactiveChild.childName,
                    'daycareName': reactiveChild.daycareName,
                  },
                );
                context.push(uri.toString());
              },
              onViewDetails: () {
                context.push('/children/${reactiveChild.childCode}');
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentAlertsSection(BuildContext context, AsyncValue<List<AlertNotification>> alertHistoryAsync) {
    return alertHistoryAsync.when(
      data: (alerts) {
        if (alerts.isEmpty) {
          return const CustomCard(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No se han registrado alertas recientes.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          );
        }

        // Mostrar un máximo de 2 alertas recientes
        final recentAlerts = alerts.take(2).toList();

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: recentAlerts.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final alert = recentAlerts[index];
            return AlertCard(
              notification: alert,
              onTap: () {
                context.push('/notifications/${alert.alertCode}');
              },
            );
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(12.0),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (e, _) => Text('Error al cargar alertas recientes: $e'),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context, WidgetRef ref) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildActionTile(
          context,
          icon: Icons.home_work_rounded,
          title: 'Ver Guarderías',
          subtitle: 'Centros vinculados',
          color: AppColors.secondary,
          onTap: () => context.push('/daycares'),
        ),
        _buildActionTile(
          context,
          icon: Icons.notifications_active_rounded,
          title: 'Ver Alertas',
          subtitle: 'Historial completo',
          color: Colors.orange,
          onTap: () => context.push('/notifications'),
        ),
        _buildActionTile(
          context,
          icon: Icons.settings_rounded,
          title: 'Ver Dispositivo',
          subtitle: 'Configuración y FCM',
          color: Colors.blueGrey,
          onTap: () => context.push('/profile'),
        ),
        _buildActionTile(
          context,
          icon: Icons.logout_rounded,
          title: 'Cerrar Sesión',
          subtitle: 'Salir del sistema',
          color: AppColors.danger,
          onTap: () async {
            await ref.read(authStateProvider.notifier).logout();
            if (context.mounted) {
              context.go('/login');
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 1),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
