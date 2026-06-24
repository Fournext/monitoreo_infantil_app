import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../daycares/presentation/providers/daycare_provider.dart';
import '../providers/child_provider.dart';
import '../widgets/child_card.dart';

class SelectChildScreen extends ConsumerWidget {
  const SelectChildScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childrenListAsync = ref.watch(childListProvider);
    final daycareListAsync = ref.watch(daycareListProvider);
    final activeChildAsync = ref.watch(activeChildProvider);

    final activeChildCode = activeChildAsync.maybeWhen(
      data: (child) => child?.code,
      orElse: () => null,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Seleccionar Niño')),
      body: childrenListAsync.when(
        data: (children) {
          if (children.isEmpty) {
            return EmptyStateWidget(
              title: 'No tienes niños vinculados',
              description:
                  'Para seleccionar un niño, primero debes vincularlo al sistema.',
              icon: Icons.face_rounded,
              buttonText: 'Vincular Niño',
              onButtonPressed: () {
                context.pushReplacement('/children/add');
              },
            );
          }

          final daycares = daycareListAsync.maybeWhen(
            data: (list) => list,
            orElse: () => [],
          );

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: children.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final child = children[index];
              final isActive = child.code == activeChildCode;

              // Buscar nombre de guardería
              final daycare = daycares.where((d) => d.code == child.daycareCode).firstOrNull;
              final daycareName = daycare?.name ?? child.daycareCode;

              return ChildCard(
                child: child,
                daycareName: daycareName,
                isActive: isActive,
                onTap: () {
                  ref
                      .read(activeChildProvider.notifier)
                      .selectChild(child.code);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Monitoreo enfocado en ${child.fullName}'),
                      backgroundColor: AppColors.success,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                  context.pop();
                },
                onSelectActive: () {
                  ref
                      .read(activeChildProvider.notifier)
                      .selectChild(child.code);
                  context.pop();
                },
              );
            },
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando listado...'),
        error: (err, _) => Center(child: Text('Error al cargar listado: $err')),
      ),
    );
  }
}
