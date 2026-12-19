import 'package:equatable/equatable.dart';

import '../../models/auth_user.dart';
import '../employee_state.dart';

enum AuthStatus {
  /// Checking stored token on startup.
  unknown,

  /// Authenticated with a valid Sanctum token and loaded user profile.
  authenticated,

  /// Signed out or token missing/expired/revoked.
  unauthenticated,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
    this.fieldErrors = const {},
    this.healthStatus = HealthStatus.unknown,
  });

  final AuthStatus status;
  final AuthUser? user;
  final bool isSubmitting;
  final String? errorMessage;
  final Map<String, String> fieldErrors;
  final HealthStatus healthStatus;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    bool clearUser = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    Map<String, String>? fieldErrors,
    HealthStatus? healthStatus,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      fieldErrors: clearError ? const {} : (fieldErrors ?? this.fieldErrors),
      healthStatus: healthStatus ?? this.healthStatus,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        isSubmitting,
        errorMessage,
        fieldErrors,
        healthStatus,
      ];
}
