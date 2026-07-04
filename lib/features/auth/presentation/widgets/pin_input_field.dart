import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class PinInputField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final String? Function(String?)? validator;

  const PinInputField({
    super.key,
    required this.controller,
    this.labelText = 'PIN',
    this.validator,
  });

  @override
  State<PinInputField> createState() => _PinInputFieldState();
}

class _PinInputFieldState extends State<PinInputField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscureText,
      keyboardType: TextInputType.number,
      maxLength: 6,
      style: const TextStyle(letterSpacing: 8, fontSize: 18, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: widget.labelText,
        labelStyle: const TextStyle(letterSpacing: 0, fontWeight: FontWeight.normal, fontSize: 14),
        hintText: '••••',
        hintStyle: const TextStyle(letterSpacing: 8),
        counterText: '',
        prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.textSecondary,
          ),
          onPressed: () {
            setState(() {
              _obscureText = !_obscureText;
            });
          },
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
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
      validator: widget.validator ?? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'El PIN es obligatorio.';
        }
        if (value.length != 4 && value.length != 6) {
          return 'El PIN debe tener 4 o 6 dígitos.';
        }
        if (!RegExp(r'^\d+$').hasMatch(value)) {
          return 'El PIN solo debe contener números.';
        }
        return null;
      },
    );
  }
}
