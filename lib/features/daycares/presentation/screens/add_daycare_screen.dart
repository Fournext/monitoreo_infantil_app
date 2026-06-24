import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../providers/daycare_provider.dart';

class AddDaycareScreen extends ConsumerStatefulWidget {
  const AddDaycareScreen({super.key});

  @override
  ConsumerState<AddDaycareScreen> createState() => _AddDaycareScreenState();
}

class _AddDaycareScreenState extends ConsumerState<AddDaycareScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isLinking = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLinking = true;
    });

    try {
      final code = _codeController.text.trim();
      final daycare = await ref.read(daycareListProvider.notifier).addDaycare(code);
      
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Vínculo exitoso con "${daycare.name}"'),
          backgroundColor: AppColors.success,
        ),
      );
      
      context.pop(); // Regresar al listado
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vincular Guardería'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ilustración o Icono Superior
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    color: AppColors.primary,
                    size: 64,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Tarjeta explicativa
              CustomCard(
                backgroundColor: AppColors.background,
                borderSide: const BorderSide(color: AppColors.border),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.textSecondary, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Solicita el código único de vinculación a la administración de tu guardería para enlazar tu dispositivo.',
                        style: AppTextStyles.bodyMedium.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Campo de entrada del Código
              const Text(
                'Código de la Guardería',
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
                  hintText: 'Ej: GUA-SCZ-001',
                  hintStyle: const TextStyle(color: AppColors.textLight),
                  prefixIcon: const Icon(Icons.vpn_key_rounded, color: AppColors.textSecondary),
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
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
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
                    return 'El código de vinculación es requerido.';
                  }
                  if (value.trim().length < 5) {
                    return 'Código demasiado corto.';
                  }
                  return null;
                },
                enabled: !_isLinking,
              ),
              const SizedBox(height: 48),

              // Botón de Envío
              CustomButton(
                text: 'Vincular Guardería',
                icon: Icons.link_rounded,
                isLoading: _isLinking,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
