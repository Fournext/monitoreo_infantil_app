import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../children/presentation/providers/child_provider.dart';
import '../providers/daycare_provider.dart';
import '../widgets/daycare_card.dart';

class DaycareListScreen extends ConsumerWidget {
  const DaycareListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daycareListAsync = ref.watch(daycareListProvider);
    final childrenListAsync = ref.watch(childListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Guarderías'),
        actions: [
          daycareListAsync.maybeWhen(
            data: (list) => list.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.add_rounded, color: AppColors.primary, size: 28),
                    onPressed: () => context.push('/daycares/add'),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: daycareListAsync.when(
        data: (daycares) {
          if (daycares.isEmpty) {
            return EmptyStateWidget(
              title: 'Aún no tienes guarderías vinculadas',
              description: 'Para comenzar el monitoreo georreferencial, debes vincular la guardería de tu hijo mediante su código.',
              icon: Icons.home_work_rounded,
              buttonText: 'Vincular Guardería',
              onButtonPressed: () {
                context.push('/daycares/add');
              },
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: daycares.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final daycare = daycares[index];
              
              // Calcular cantidad de niños vinculados a esta guardería
              final count = childrenListAsync.maybeWhen(
                data: (children) => children.where((c) => c.daycareCode == daycare.code).length,
                orElse: () => 0,
              );

              return DaycareCard(
                daycare: daycare,
                childrenCount: count,
                onTap: () {
                  context.push('/daycares/${daycare.code}');
                },
              );
            },
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando guarderías...'),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error al cargar guarderías: $error',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      floatingActionButton: daycareListAsync.maybeWhen(
        data: (list) => list.isNotEmpty
            ? FloatingActionButton(
                onPressed: () => context.push('/daycares/add'),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.add_rounded, size: 28),
              )
            : null,
        orElse: () => null,
      ),
    );
  }
}
