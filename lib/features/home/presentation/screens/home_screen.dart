import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../children/presentation/providers/child_provider.dart';
import '../../../daycares/presentation/providers/daycare_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../notifications/presentation/widgets/alert_card.dart';
import '../widgets/monitored_child_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Monitorear los estados principales
    final daycareListAsync = ref.watch(daycareListProvider);
    final childListAsync = ref.watch(monitoredChildrenProvider); // Usamos monitoredChildrenProvider para tener datos en vivo
    final alertHistoryAsync = ref.watch(notificationHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitoreo SIG'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            tooltip: 'Configuración del dispositivo',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: daycareListAsync.when(
        data: (daycares) {
          if (daycares.isEmpty) {
            return EmptyStateWidget(
              title: 'Primero debes agregar una guardería',
              description: 'Para iniciar el monitoreo georreferencial, debes vincular tu primera guardería mediante su código de servicio.',
              icon: Icons.home_work_rounded,
              buttonText: 'Vincular Guardería',
              onButtonPressed: () => context.push('/daycares/add'),
            );
          }

          return childListAsync.when(
            data: (children) {
              if (children.isEmpty) {
                return EmptyStateWidget(
                  title: 'Aún no tienes niños vinculados',
                  description: 'Vincule a sus niños usando el código de alumno para visualizar su estado de localización.',
                  icon: Icons.face_rounded,
                  buttonText: 'Vincular Niño',
                  onButtonPressed: () => context.push('/children/add'),
                );
              }

              // Calcular métricas
              final activeAlertsCount = children.where((c) => c.hasActiveAlert).length;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Encabezado de bienvenida
                    _buildWelcomeHeader(),
                    const SizedBox(height: 20),

                    // Resumen de Métricas
                    _buildSummarySection(children.length, daycares.length, activeAlertsCount),
                    const SizedBox(height: 24),

                    // Carrusel de Niños Monitoreados
                    const Text(
                      'Niños Monitoreados',
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    _buildChildrenCarousel(context, children, daycares),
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
                          onPressed: () => context.push('/history'),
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
                    _buildQuickActionsGrid(context),
                    const SizedBox(height: 16),
                  ],
                ),
              );
            },
            loading: () => const LoadingWidget(message: 'Cargando niños vinculados...'),
            error: (e, _) => Center(child: Text('Error al cargar niños: $e')),
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando servicios...'),
        error: (e, _) => Center(child: Text('Error al inicializar: $e')),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monitoreo Infantil',
          style: AppTextStyles.headingLarge.copyWith(color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        const Text(
          'Supervisa la seguridad de tus niños vinculados.',
          style: TextStyle(
            fontSize: 14,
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
            label: activeAlertsCount == 1 ? 'Alerta' : 'Alertas',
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

  Widget _buildChildrenCarousel(BuildContext context, List children, List daycares) {
    return SizedBox(
      height: 235,
      child: PageView.builder(
        controller: PageController(viewportFraction: 0.9),
        itemCount: children.length,
        itemBuilder: (context, index) {
          final child = children[index];
          // Buscar guardería del niño
          final daycare = daycares.where((d) => d.code == child.daycareCode).firstOrNull ?? daycares.first;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: MonitoredChildCard(
              child: child,
              daycare: daycare,
              onViewLocation: () {
                final uri = Uri(
                  path: '/children/${child.code}/live-map',
                  queryParameters: {
                    'daycareCode': daycare.code,
                    'childName': child.fullName,
                    'daycareName': daycare.name,
                  },
                );
                context.push(uri.toString());
              },
              onViewDetails: () {
                context.push('/children/${child.code}');
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecentAlertsSection(BuildContext context, AsyncValue alertHistoryAsync) {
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
                context.push('/detail/${alert.alertId}');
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

  Widget _buildQuickActionsGrid(BuildContext context) {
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
          icon: Icons.person_add_rounded,
          title: 'Vincular Niño',
          subtitle: 'Ingresar código',
          color: AppColors.primary,
          route: '/children/add',
        ),
        _buildActionTile(
          context,
          icon: Icons.add_business_rounded,
          title: 'Vincular Guardería',
          subtitle: 'Registrar centro',
          color: AppColors.secondary,
          route: '/daycares/add',
        ),
        _buildActionTile(
          context,
          icon: Icons.history_rounded,
          title: 'Historial Alertas',
          subtitle: 'Buscar registros',
          color: Colors.orange,
          route: '/history',
        ),
        _buildActionTile(
          context,
          icon: Icons.settings_rounded,
          title: 'Mi Dispositivo',
          subtitle: 'Permisos y Token',
          color: Colors.blueGrey,
          route: '/profile',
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
    required String route,
  }) {
    return CustomCard(
      onTap: () => context.push(route),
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
