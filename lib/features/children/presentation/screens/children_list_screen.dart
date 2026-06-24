import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../daycares/presentation/providers/daycare_provider.dart';
import '../providers/child_provider.dart';
import '../widgets/child_card.dart';

class ChildrenListScreen extends ConsumerStatefulWidget {
  final String? initialDaycareCode;

  const ChildrenListScreen({
    super.key,
    this.initialDaycareCode,
  });

  @override
  ConsumerState<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends ConsumerState<ChildrenListScreen> {
  String? _selectedDaycareCode;

  @override
  void initState() {
    super.initState();
    _selectedDaycareCode = widget.initialDaycareCode;
  }

  @override
  Widget build(BuildContext context) {
    final childrenListAsync = ref.watch(childListProvider);
    final daycareListAsync = ref.watch(daycareListProvider);
    final activeChildAsync = ref.watch(activeChildProvider);

    final activeChildCode = activeChildAsync.maybeWhen(
      data: (child) => child?.code,
      orElse: () => null,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Niños'),
        actions: [
          childrenListAsync.maybeWhen(
            data: (list) => list.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.person_add_rounded, color: AppColors.primary, size: 26),
                    onPressed: () => context.push('/children/add'),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: childrenListAsync.when(
        data: (children) {
          if (children.isEmpty) {
            return EmptyStateWidget(
              title: 'Aún no tienes niños vinculados',
              description: 'Para iniciar el monitoreo de geocercas, debes vincular a tus niños usando los códigos provistos por su guardería.',
              icon: Icons.face_rounded,
              buttonText: 'Vincular Niño',
              onButtonPressed: () {
                context.push('/children/add');
              },
            );
          }

          // Obtener guarderías para el filtro
          final daycares = daycareListAsync.maybeWhen(
            data: (list) => list,
            orElse: () => [],
          );

          // Filtrar la lista localmente
          final filteredChildren = _selectedDaycareCode == null
              ? children
              : children.where((c) => c.daycareCode == _selectedDaycareCode).toList();

          return Column(
            children: [
              // Barra de filtros por guardería (si hay guarderías vinculadas)
              if (daycares.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.filter_list_rounded, color: AppColors.textSecondary, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String?>(
                              value: _selectedDaycareCode,
                              hint: const Text('Filtrar por guardería'),
                              icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.primary),
                              isExpanded: true,
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text('Todas las guarderías'),
                                ),
                                ...daycares.map((daycare) {
                                  return DropdownMenuItem<String?>(
                                    value: daycare.code,
                                    child: Text(daycare.name),
                                  );
                                }),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  _selectedDaycareCode = value;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Listado de niños
              Expanded(
                child: filteredChildren.isEmpty
                    ? const EmptyStateWidget(
                        title: 'Sin niños en esta guardería',
                        description: 'No hay niños vinculados en la guardería seleccionada.',
                        icon: Icons.face_rounded,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(20),
                        itemCount: filteredChildren.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final child = filteredChildren[index];
                          
                          // Buscar nombre de guardería
                          final daycare = daycares.where((d) => d.code == child.daycareCode).firstOrNull;
                          final name = daycare?.name ?? child.daycareCode;

                          return ChildCard(
                            child: child,
                            daycareName: name,
                            isActive: child.code == activeChildCode,
                            onTap: () {
                              context.push('/children/${child.code}');
                            },
                            onSelectActive: () {
                              ref.read(activeChildProvider.notifier).selectChild(child.code);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Niño activo cambiado a ${child.fullName}'),
                                  backgroundColor: AppColors.success,
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Cargando niños...'),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error al cargar niños: $error',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.danger),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      floatingActionButton: childrenListAsync.maybeWhen(
        data: (list) => list.isNotEmpty
            ? FloatingActionButton(
                onPressed: () => context.push('/children/add'),
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.person_add_rounded, size: 26),
              )
            : null,
        orElse: () => null,
      ),
    );
  }
}
