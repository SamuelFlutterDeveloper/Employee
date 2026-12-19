import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/api_exception.dart';
import '../../services/employee_api_service.dart';
import '../../services/token_storage.dart';
import '../employee_state.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Handles Laravel Sanctum authentication lifecycle: startup token check,
/// login, logout, health check, and session expiration.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required EmployeeApiService apiService,
    required TokenStorage tokenStorage,
  })  : _apiService = apiService,
        _tokenStorage = tokenStorage,
        super(const AuthState()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthHealthCheckRequested>(_onHealthCheck);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthSessionExpired>(_onSessionExpired);
    on<AuthErrorCleared>(_onErrorCleared);
  }

  final EmployeeApiService _apiService;
  final TokenStorage _tokenStorage;

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.unknown, clearError: true));
    add(const AuthHealthCheckRequested());

    String? savedToken;
    try {
      savedToken = await _tokenStorage.readToken();
    } catch (_) {
      savedToken = null;
    }

    if (savedToken == null || savedToken.trim().isEmpty) {
      _apiService.clearAccessToken();
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          clearError: true,
        ),
      );
      return;
    }

    _apiService.setAccessToken(savedToken);
    try {
      final user = await _apiService.getCurrentUser();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await _clearLocalSession();
      }
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
          errorMessage: e.isUnauthorized
              ? 'Your previous session expired. Please sign in again.'
              : e.message,
        ),
      );
    }
  }

  Future<void> _onHealthCheck(
    AuthHealthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _checkHealth(emit);
  }

  Future<void> _checkHealth(Emitter<AuthState> emit) async {
    emit(state.copyWith(healthStatus: HealthStatus.checking));
    try {
      final ok = await _apiService.checkHealth();
      emit(
        state.copyWith(
          healthStatus: ok ? HealthStatus.healthy : HealthStatus.unhealthy,
        ),
      );
    } on ApiException {
      emit(state.copyWith(healthStatus: HealthStatus.unhealthy));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
      ),
    );
    try {
      final session = await _apiService.login(
        username: event.username,
        password: event.password,
      );
      await _tokenStorage.writeToken(session.token);
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: session.user,
          isSubmitting: false,
          healthStatus: HealthStatus.healthy,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          errorMessage: e.message,
          fieldErrors: e.fieldErrors,
        ),
      );
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isSubmitting: true,
        clearError: true,
      ),
    );
    try {
      final session = await _apiService.register(
        name: event.name,
        username: event.username,
        email: event.email,
        password: event.password,
        passwordConfirmation: event.passwordConfirmation,
      );
      await _tokenStorage.writeToken(session.token);
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: session.user,
          isSubmitting: false,
          healthStatus: HealthStatus.healthy,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          isSubmitting: false,
          errorMessage: e.message,
          fieldErrors: e.fieldErrors,
        ),
      );
    }
  }

  void _onErrorCleared(
    AuthErrorCleared event,
    Emitter<AuthState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true));
    try {
      await _apiService.logout();
    } on ApiException {
      // Always remove the local token copy even if network logout fails.
      _apiService.clearAccessToken();
    } finally {
      await _clearLocalSession();
    }
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isSubmitting: false,
        clearError: true,
      ),
    );
  }

  Future<void> _onSessionExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    await _clearLocalSession();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        isSubmitting: false,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _clearLocalSession() async {
    _apiService.clearAccessToken();
    try {
      await _tokenStorage.deleteToken();
    } catch (_) {
      // Ignore secure storage deletion failures.
    }
  }
}
