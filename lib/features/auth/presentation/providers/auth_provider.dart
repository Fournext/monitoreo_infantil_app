import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/guardian.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/change_pin_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_guardian_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

// Repository Provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return AuthRepositoryImpl(AuthRemoteDataSource(dioClient), secureStorage);
});

// UseCases Providers
final loginGuardianUseCaseProvider = Provider<LoginGuardianUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LoginGuardianUseCase(repository);
});

final changePinUseCaseProvider = Provider<ChangePinUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return ChangePinUseCase(repository);
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return LogoutUseCase(repository);
});

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return GetCurrentUserUseCase(repository);
});

// Auth States
enum AuthStatus {
  initial,
  loading,
  authenticated,
  mustChangePin,
  unauthenticated,
  error,
}

class AuthState {
  final AuthStatus status;
  final Guardian? guardian;
  final String? errorMessage;

  const AuthState({required this.status, this.guardian, this.errorMessage});

  factory AuthState.initial() => const AuthState(status: AuthStatus.initial);
  factory AuthState.loading() => const AuthState(status: AuthStatus.loading);
  factory AuthState.authenticated(Guardian guardian) =>
      AuthState(status: AuthStatus.authenticated, guardian: guardian);
  factory AuthState.mustChangePin(Guardian guardian) =>
      AuthState(status: AuthStatus.mustChangePin, guardian: guardian);
  factory AuthState.unauthenticated() =>
      const AuthState(status: AuthStatus.unauthenticated);
  factory AuthState.error(String message, {Guardian? guardian}) => AuthState(
    status: AuthStatus.error,
    errorMessage: message,
    guardian: guardian,
  );
}

// Auth State Notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final LoginGuardianUseCase _loginUseCase;
  final ChangePinUseCase _changePinUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  AuthNotifier({
    required LoginGuardianUseCase loginUseCase,
    required ChangePinUseCase changePinUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
  }) : _loginUseCase = loginUseCase,
       _changePinUseCase = changePinUseCase,
       _logoutUseCase = logoutUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       super(AuthState.initial()) {
    checkSession();
  }

  Future<void> checkSession() async {
    try {
      final guardian = await _getCurrentUserUseCase.execute();
      if (guardian != null) {
        if (guardian.mustChangePin) {
          state = AuthState.mustChangePin(guardian);
        } else {
          state = AuthState.authenticated(guardian);
        }
      } else {
        state = AuthState.unauthenticated();
      }
    } catch (_) {
      state = AuthState.unauthenticated();
    }
  }

  Future<void> login(String code, String pin) async {
    state = AuthState.loading();
    try {
      final session = await _loginUseCase.execute(code, pin);
      final guardian = session.guardian;
      if (guardian.mustChangePin) {
        state = AuthState.mustChangePin(guardian);
      } else {
        state = AuthState.authenticated(guardian);
      }
    } catch (e) {
      state = AuthState.error(e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> changePin(
    String currentPin,
    String newPin,
    String confirmPin,
  ) async {
    final currentGuardian = state.guardian;
    state = AuthState.loading();
    try {
      await _changePinUseCase.execute(
        currentPin: currentPin,
        newPin: newPin,
        confirmPin: confirmPin,
      );

      if (currentGuardian != null) {
        final updatedGuardian = Guardian(
          id: currentGuardian.id,
          code: currentGuardian.code,
          fullName: currentGuardian.fullName,
          email: currentGuardian.email,
          phone: currentGuardian.phone,
          status: currentGuardian.status,
          mustChangePin: false,
        );
        state = AuthState.authenticated(updatedGuardian);
      } else {
        await checkSession();
      }
    } catch (e) {
      state = AuthState.error(
        e.toString().replaceAll('Exception: ', ''),
        guardian: currentGuardian,
      );
    }
  }

  Future<void> logout() async {
    state = AuthState.loading();
    try {
      await _logoutUseCase.execute();
      state = AuthState.unauthenticated();
    } catch (e) {
      state = AuthState.error(e.toString());
    }
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final loginUseCase = ref.watch(loginGuardianUseCaseProvider);
  final changePinUseCase = ref.watch(changePinUseCaseProvider);
  final logoutUseCase = ref.watch(logoutUseCaseProvider);
  final getCurrentUserUseCase = ref.watch(getCurrentUserUseCaseProvider);

  return AuthNotifier(
    loginUseCase: loginUseCase,
    changePinUseCase: changePinUseCase,
    logoutUseCase: logoutUseCase,
    getCurrentUserUseCase: getCurrentUserUseCase,
  );
});
