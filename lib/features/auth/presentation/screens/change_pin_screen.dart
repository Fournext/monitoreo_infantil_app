import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../devices/presentation/providers/device_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/pin_input_field.dart';

class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPinController = TextEditingController();
  final _newPinController = TextEditingController();
  final _confirmPinController = TextEditingController();

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  void _onChangePinPressed() {
    if (_formKey.currentState!.validate()) {
      final currentPin = _currentPinController.text.trim();
      final newPin = _newPinController.text.trim();
      final confirmPin = _confirmPinController.text.trim();

      ref
          .read(authStateProvider.notifier)
          .changePin(currentPin, newPin, confirmPin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    // Escuchar cambios de estado para redirección tras actualizar PIN
    ref.listen<AuthState>(authStateProvider, (previous, next) async {
      if (next.status == AuthStatus.authenticated) {
        // Registrar token FCM al cambiar PIN con éxito
        try {
          final fcmService = ref.read(firebaseMessagingServiceProvider);
          final token = await fcmService.getFcmToken();
          if (token != null) {
            final registerFcmTokenUseCase = ref.read(
              registerFcmTokenUseCaseProvider,
            );
            await registerFcmTokenUseCase.execute(
              fcmToken: token,
              platform: 'android',
              deviceIdentifier: 'device-123',
            );
          }
        } catch (_) {}

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('PIN actualizado correctamente.'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.go('/home');
        }
      } else if (next.status == AuthStatus.error && next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    final isLoading = authState.status == AuthStatus.loading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Actualización de PIN'),
        automaticallyImplyLeading: false, // Forzar a completar el flujo
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Cancelar y salir',
            onPressed: () {
              ref.read(authStateProvider.notifier).logout();
              context.go('/login');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 16.0,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Alerta informativa
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.amber,
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cambio de PIN obligatorio',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Por motivos de seguridad, debes actualizar el PIN temporal proporcionado por la guardería antes de continuar.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // PIN Actual
                  PinInputField(
                    controller: _currentPinController,
                    labelText: 'PIN Actual',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El PIN actual es obligatorio.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // PIN Nuevo
                  PinInputField(
                    controller: _newPinController,
                    labelText: 'Nuevo PIN',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nuevo PIN es obligatorio.';
                      }
                      if (value.length != 4 && value.length != 6) {
                        return 'El nuevo PIN debe tener 4 o 6 dígitos.';
                      }
                      if (value == _currentPinController.text.trim()) {
                        return 'El nuevo PIN no puede ser igual al actual.';
                      }
                      if (!RegExp(r'^\d+$').hasMatch(value)) {
                        return 'El PIN solo debe contener números.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Confirmar PIN Nuevo
                  PinInputField(
                    controller: _confirmPinController,
                    labelText: 'Confirmar Nuevo PIN',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Debe confirmar el nuevo PIN.';
                      }
                      if (value != _newPinController.text.trim()) {
                        return 'El PIN de confirmación no coincide.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  // Botón enviar
                  CustomButton(
                    text: 'Actualizar PIN',
                    icon: Icons.vpn_key_rounded,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _onChangePinPressed,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
