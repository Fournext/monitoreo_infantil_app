import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:monitoreo_infantil_app/shared/widgets/empty_state_widget.dart';
import 'package:monitoreo_infantil_app/shared/widgets/loading_widget.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../daycares/presentation/providers/daycare_provider.dart';
import '../providers/child_provider.dart';

class AddChildScreen extends ConsumerStatefulWidget {
  final String? preselectedDaycareCode;

  const AddChildScreen({super.key, this.preselectedDaycareCode});

  @override
  ConsumerState<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends ConsumerState<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  String? _selectedDaycareCode;
  bool _isLinking = false;

  @override
  void initState() {
    super.initState();
    _selectedDaycareCode = widget.preselectedDaycareCode;
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDaycareCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona una guardería.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isLinking = true;
    });

    try {
      final code = _codeController.text.trim();
      final child = await ref
          .read(childListProvider.notifier)
          .addChild(code, _selectedDaycareCode!);

      // Actualizar el niño activo si corresponde
      await ref.read(activeChildProvider.notifier).loadActiveChild();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Niño "${child.fullName}" vinculado exitosamente.'),
          backgroundColor: AppColors.success,
        ),
      );

      context.pop();
    } catch (e) {
      setState(() {
        _isLinking = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final daycareListAsync = ref.watch(daycareListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Vincular Niño')),
      body: daycareListAsync.when(
        data: (daycares) {
          if (daycares.isEmpty) {
            return EmptyStateWidget(
              title: 'Primero debes vincular una guardería',
              description:
                  'Para poder vincular niños, primero debes enlazar la guardería a la que asisten.',
              icon: Icons.home_work_rounded,
              buttonText: 'Vincular Guardería',
              onButtonPressed: () {
                context.push('/daycares/add');
              },
            );
          }

          // Si el preseleccionado no está configurado o no es válido, elegir el primero
          if (_selectedDaycareCode == null ||
              !daycares.any(
                (element) => element.code == _selectedDaycareCode,
              )) {
            _selectedDaycareCode = daycares.first.code;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Icono Superior
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.child_care_rounded,
                        color: AppColors.primary,
                        size: 64,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Info Card
                  CustomCard(
                    backgroundColor: AppColors.background,
                    borderSide: const BorderSide(color: AppColors.border),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.textSecondary,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ingresa el código único del niño proporcionado por el personal administrativo de la guardería.',
                            style: AppTextStyles.bodyMedium.copyWith(
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Selector de Guardería
                  const Text(
                    'Seleccionar Guardería',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedDaycareCode,
                        icon: const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: AppColors.primary,
                        ),
                        isExpanded: true,
                        items: daycares.map((daycare) {
                          return DropdownMenuItem<String>(
                            value: daycare.code,
                            child: Text(daycare.name),
                          );
                        }).toList(),
                        onChanged: _isLinking
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedDaycareCode = value;
                                });
                              },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Campo código del Niño
                  const Text(
                    'Código del Niño',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: 'Ej: NIN-8F42K',
                      hintStyle: const TextStyle(color: AppColors.textLight),
                      prefixIcon: const Icon(
                        Icons.badge_rounded,
                        color: AppColors.textSecondary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.danger),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El código del niño es requerido.';
                      }
                      if (value.trim().length < 5) {
                        return 'Código demasiado corto.';
                      }
                      return null;
                    },
                    enabled: !_isLinking,
                  ),
                  const SizedBox(height: 48),

                  // Botón Vincular
                  CustomButton(
                    text: 'Vincular Niño',
                    icon: Icons.link_rounded,
                    isLoading: _isLinking,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          );
        },
        loading: () =>
            const LoadingWidget(message: 'Preparando vinculación...'),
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
    );
  }
}
