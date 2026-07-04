import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../../../../shared/widgets/custom_card.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  String _token = 'Cargando token...';
  String _permissionStatus = 'Cargando...';
  bool _isLoadingToken = true;
  bool _isRequestingPermission = false;

  @override
  void initState() {
    super.initState();
    _loadDeviceData();
  }

  Future<void> _loadDeviceData() async {
    setState(() {
      _isLoadingToken = true;
    });

    try {
      final fcmService = ref.read(firebaseMessagingServiceProvider);

      // Obtener el token
      final token = await fcmService.getFcmToken();

      // Obtener los permisos
      final settings = await fcmService.getNotificationSettings();
      final statusStr = _parsePermissionStatus(settings.authorizationStatus);

      setState(() {
        _token =
            token ??
            'No se pudo obtener el token (Verifica conexión o config de Firebase)';
        _permissionStatus = statusStr;
        _isLoadingToken = false;
      });
    } catch (e) {
      setState(() {
        _token = 'Error al cargar token: $e';
        _permissionStatus = 'Error';
        _isLoadingToken = false;
      });
    }
  }

  Future<void> _requestPermissions() async {
    setState(() {
      _isRequestingPermission = true;
    });

    try {
      final fcmService = ref.read(firebaseMessagingServiceProvider);
      final settings = await fcmService.requestPermissions();
      final statusStr = _parsePermissionStatus(settings.authorizationStatus);

      setState(() {
        _permissionStatus = statusStr;
        _isRequestingPermission = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Permisos de notificaciones actualizados: $statusStr'),
          backgroundColor: AppColors.success,
        ),
      );

      // Intentar recargar el token por si ahora ya se puede obtener
      await _loadDeviceData();
    } catch (e) {
      setState(() {
        _isRequestingPermission = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al solicitar permisos: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  String _parsePermissionStatus(dynamic authorizationStatus) {
    // Mapper del enum de Firebase
    final statusName = authorizationStatus.toString();
    if (statusName.contains('authorized')) {
      return 'Autorizado (Permitido)';
    } else if (statusName.contains('denied')) {
      return 'Denegado (Bloqueado)';
    } else if (statusName.contains('provisional')) {
      return 'Provisional';
    } else if (statusName.contains('notDetermined')) {
      return 'No determinado';
    }
    return 'Desconocido';
  }

  void _copyTokenToClipboard() {
    Clipboard.setData(ClipboardData(text: _token));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Token copiado al portapapeles'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuthorized = _permissionStatus.contains('Autorizado');
    final authState = ref.watch(authStateProvider);
    final guardian = authState.guardian;

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración del Dispositivo')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Sección Perfil Tutor Mock
            CustomCard(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          guardian?.fullName ?? 'Cargando tutor...',
                          style: AppTextStyles.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          guardian != null ? 'Código: ${guardian.code}' : 'Tutor Principal',
                          style: AppTextStyles.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Sección Estado de Permisos
            const Text('Notificaciones Push', style: AppTextStyles.titleMedium),
            const SizedBox(height: 8),
            CustomCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estado de Permisos',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isAuthorized
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.danger.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _permissionStatus,
                          style: TextStyle(
                            color: isAuthorized
                                ? AppColors.success
                                : AppColors.danger,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Se requieren permisos de notificaciones para poder enviarle alertas de emergencia cuando el niño salga de la guardería en tiempo real.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Solicitar Permisos',
                    icon: Icons.notifications_active_rounded,
                    isLoading: _isRequestingPermission,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    textColor: AppColors.primary,
                    onPressed: _requestPermissions,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Sección Token FCM
            const Text(
              'Identificador FCM del Dispositivo',
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: 8),
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Token de Registro para el Backend:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: _isLoadingToken
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : SelectableText(
                            _token,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Copiar Token',
                    icon: Icons.copy_all_rounded,
                    onPressed: _isLoadingToken ? null : _copyTokenToClipboard,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Sección Información del Backend (Futura Conexión)
            CustomCard(
              backgroundColor: AppColors.background,
              borderSide: const BorderSide(color: AppColors.border),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.api_rounded, color: AppColors.textSecondary),
                      SizedBox(width: 8),
                      Text(
                        'Integración con Backend',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Este token se registra automáticamente en el servidor al iniciar sesión, permitiendo recibir alertas instantáneas si su hijo/a sale del área delimitada por el geocerca.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
