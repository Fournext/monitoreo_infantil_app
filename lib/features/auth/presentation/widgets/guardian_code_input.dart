import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class GuardianCodeInput extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const GuardianCodeInput({
    super.key,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.characters,
      decoration: InputDecoration(
        labelText: 'Código de Tutor',
        hintText: 'TUT-XXXXX',
        prefixIcon: const Icon(Icons.badge_outlined, color: AppColors.primary),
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
      ),
      validator: validator ?? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'El código de tutor es obligatorio.';
        }
        if (!value.trim().toUpperCase().startsWith('TUT-')) {
          return 'Debe comenzar con "TUT-".';
        }
        if (value.trim().length < 5) {
          return 'El código ingresado es demasiado corto.';
        }
        return null;
      },
    );
  }
}
