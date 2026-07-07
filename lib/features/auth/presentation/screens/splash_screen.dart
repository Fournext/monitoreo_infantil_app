import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../../devices/presentation/providers/device_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _fadeController.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // 1. Esperar al menos 2 segundos para dar tiempo a la animación
    final minDelay = Future.delayed(const Duration(seconds: 2));
    
    // 2. Inicializar los servicios de Firebase Cloud Messaging y registrar token FCM si corresponde
    final initFirebase = Future(() async {
      try {
        final fcmService = ref.read(firebaseMessagingServiceProvider);
        await fcmService.init();
        
        // Solicitar permisos de manera inicial
        final settings = await fcmService.requestPermissions();
        // ignore: avoid_print
        print('[SplashScreen] Estado del permiso de notificaciones: ${settings.authorizationStatus}');
        
        // ignore: avoid_print
        print('[SplashScreen] Obteniendo token FCM...');
        final token = await fcmService.getFcmToken();
        // ignore: avoid_print
        print('[SplashScreen] Token FCM obtenido: $token');
        
        final hasSession = await ref.read(authRepositoryProvider).hasSession();
        // ignore: avoid_print
        print('[SplashScreen] ¿Tiene sesión activa?: $hasSession');
        
        if (hasSession && token != null) {
          // ignore: avoid_print
          print('[SplashScreen] Registrando token FCM en el servidor...');
          final registerFcmTokenUseCase = ref.read(registerFcmTokenUseCaseProvider);
          await registerFcmTokenUseCase.execute(
            fcmToken: token,
            platform: 'android',
            deviceIdentifier: 'device-123',
          );
          // ignore: avoid_print
          print('[SplashScreen] Registro de token FCM completado con éxito.');
        }
      } catch (e) {
        // ignore: avoid_print
        print('[SplashScreen FCM Init Warning] $e');
      }
    });

    // 3. Pre-cargar el historial de notificaciones desde el repositorio
    final initNotifications = Future(() async {
      try {
        await ref.read(notificationHistoryProvider.notifier).loadNotifications();
      } catch (_) {}
    });

    // 4. Verificar sesión del tutor
    final initSession = ref.read(authStateProvider.notifier).checkSession();

    // Esperar a que todo se complete
    await Future.wait([minDelay, initFirebase, initNotifications, initSession]);

    // Redirigir según el estado obtenido
    if (mounted) {
      final authState = ref.read(authStateProvider);
      if (authState.status == AuthStatus.authenticated) {
        context.go('/home');
      } else if (authState.status == AuthStatus.mustChangePin) {
        context.go('/change-pin');
      } else {
        context.go('/login');
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Contenedor del Icono/Logo
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    )
                  ],
                ),
                child: const Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.pin_drop_rounded,
                        color: AppColors.danger,
                        size: 54,
                      ),
                      Positioned(
                        top: 24,
                        child: Icon(
                          Icons.face_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Nombre de la App
              Text(
                'Monitoreo Infantil',
                style: AppTextStyles.headingLarge.copyWith(
                  color: Colors.white,
                  fontSize: 30,
                ),
              ),
              const SizedBox(height: 6),
              
              // Subtítulo
              Text(
                'Sistema de Alertas Georreferenciales',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 64),
              
              // Indicador de carga
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
