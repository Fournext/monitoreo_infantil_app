import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../devices/presentation/providers/device_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/guardian_code_input.dart';
import '../widgets/pin_input_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (_formKey.currentState!.validate()) {
      final code = _codeController.text.trim().toUpperCase();
      final pin = _pinController.text.trim();
      ref.read(authStateProvider.notifier).login(code, pin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    // Escuchar cambios de estado para redirección
    ref.listen<AuthState>(authStateProvider, (previous, next) async {
      if (next.status == AuthStatus.authenticated) {
        // Registrar token FCM al iniciar sesión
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
          context.go('/home');
        }
      } else if (next.status == AuthStatus.mustChangePin) {
        context.go('/change-pin');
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
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo de la App
                  Center(
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.pin_drop_rounded,
                              color: AppColors.danger,
                              size: 48,
                            ),
                            Positioned(
                              top: 20,
                              child: Icon(
                                Icons.face_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Título principal
                  Text(
                    'Ingreso de tutor',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headingLarge.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Explicativo
                  Text(
                    'Ingresa tu código de tutor y PIN proporcionados por la guardería.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // Campo: Código de tutor
                  GuardianCodeInput(controller: _codeController),
                  const SizedBox(height: 20),

                  // Campo: PIN
                  PinInputField(
                    controller: _pinController,
                    labelText: 'PIN de Acceso',
                  ),
                  const SizedBox(height: 30),

                  // Mensaje de error (si existiera en estado)
                  if (authState.status == AuthStatus.error &&
                      authState.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20.0),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.danger.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          authState.errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.danger,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),

                  // Botón ingresar
                  CustomButton(
                    text: 'Ingresar',
                    icon: Icons.login_rounded,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _onLoginPressed,
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'SIG de Monitoreo Infantil Georreferencial',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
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
