import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../children/presentation/providers/child_provider.dart';
import '../../../children/presentation/widgets/child_card.dart';
import '../providers/daycare_provider.dart';

class DaycareDetailScreen extends ConsumerWidget {
  final String daycareCode;

  const DaycareDetailScreen({
    super.key,
    required this.daycareCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daycareListAsync = ref.watch(daycareListProvider);
    final childrenListAsync = ref.watch(childListProvider);
    final activeChildAsync = ref.watch(activeChildProvider);

    return daycareListAsync.when(
      data: (list) {
        // Buscar la guardería vinculada
        final daycare = list.firstWhere(
          (element) => element.code == daycareCode,
          orElse: () => throw Exception('Guardería no encontrada'),
        );

        // Filtrar niños asociados a esta guardería
        final children = childrenListAsync.maybeWhen(
          data: (childrenList) => childrenList.where((c) => c.daycareCode == daycareCode).toList(),
          orElse: () => [],
        );

        final activeChildCode = activeChildAsync.maybeWhen(
          data: (child) => child?.code,
          orElse: () => null,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle de Guardería'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabecera Ficha Guardería
                CustomCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.home_work_rounded, color: AppColors.primary, size: 36),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              daycare.name,
                              style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Código: ${daycare.code}',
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
                  'Información General',
                  style: AppTextStyles.titleMedium,
                ),
                const SizedBox(height: 8),
                CustomCard(
                  child: Column(
                    children: [
                      _buildDetailRow(Icons.location_on_rounded, 'Dirección', daycare.address),
                      const Divider(height: 24, color: AppColors.border),
                      _buildDetailRow(Icons.verified_rounded, 'Estado de Servicio', daycare.status == 'ACTIVE' ? 'Activo' : 'Inactivo'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Listado de niños vinculados
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Niños Vinculados',
                      style: AppTextStyles.titleMedium,
                    ),
                    TextButton.icon(
                      onPressed: () {
                        context.push('/children/add?daycareCode=$daycareCode');
                      },
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Agregar Niño', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (children.isEmpty)
                  CustomCard(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    child: Center(
                      child: Column(
                        children: [
                          const Icon(Icons.face_rounded, size: 48, color: AppColors.textLight),
                          const SizedBox(height: 12),
                          const Text(
                            'No tienes niños vinculados en esta guardería.',
                            style: AppTextStyles.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          CustomButton(
                            text: 'Vincular Niño',
                            icon: Icons.add_rounded,
                            backgroundColor: AppColors.primary.withOpacity(0.08),
                            textColor: AppColors.primary,
                            onPressed: () {
                              context.push('/children/add?daycareCode=$daycareCode');
                            },
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: children.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final child = children[index];
                      return ChildCard(
                        child: child,
                        daycareName: daycare.name,
                        isActive: child.code == activeChildCode,
                        onTap: () {
                          context.push('/children/${child.code}');
                        },
                        onSelectActive: () {
                          ref.read(activeChildProvider.notifier).selectChild(child.code);
                        },
                      );
                    },
                  ),

                const SizedBox(height: 36),

                // Ver alertas de esta guardería
                CustomButton(
                  text: 'Ver Alertas de esta Guardería',
                  icon: Icons.notifications_active_rounded,
                  backgroundColor: AppColors.danger.withOpacity(0.08),
                  textColor: AppColors.danger,
                  onPressed: () {
                    context.push('/history?daycareCode=$daycareCode');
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
              'No se pudo encontrar la guardería vinculada.',
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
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
                style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
