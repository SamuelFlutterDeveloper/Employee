import 'package:equatable/equatable.dart';

import '../../models/auth_user.dart';

enum AuthStatus {
  /// Checking stored token on startup.
  unknown,

  /// Authenticated with a valid management JWT token and loaded profile.
  authenticated,

  /// Signed out or token missing/expired.
  unauthenticated,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.registeredUsername,
    this.fieldErrors = const {},
  });

  final AuthStatus status;
  final AuthUser? user;
  final bool isSubmitting;
  final String? errorMessage;

  /// One-time confirmation message (e.g. after creating a management account).
  final String? successMessage;

  /// Username created during registration so LoginScreen can pre-fill it.
  final String? registeredUsername;
  final Map<String, String> fieldErrors;

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    bool clearUser = false,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
    String? registeredUsername,
    bool clearRegisteredUsername = false,
    Map<String, String>? fieldErrors,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      registeredUsername: clearRegisteredUsername
          ? null
          : (registeredUsername ?? this.registeredUsername),
      fieldErrors: clearError ? const {} : (fieldErrors ?? this.fieldErrors),
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        isSubmitting,
        errorMessage,
        successMessage,
        registeredUsername,
        fieldErrors,
      ];
}
