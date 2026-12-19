import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// Checks for a saved Sanctum token on startup and validates it with `/api/auth/me`.
final class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Checks public `/api/health` status (used on the login screen).
final class AuthHealthCheckRequested extends AuthEvent {
  const AuthHealthCheckRequested();
}

/// Submits username and password to `POST /api/auth/login`.
final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.username,
    required this.password,
  });

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

/// Submits account creation fields to `POST /api/auth/register`.
final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.name,
    required this.username,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });

  final String name;
  final String username;
  final String email;
  final String password;
  final String passwordConfirmation;

  @override
  List<Object?> get props => [
        name,
        username,
        email,
        password,
        passwordConfirmation,
      ];
}

/// Clears any displayed auth error message and field-level validation errors.
final class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}

/// Calls `POST /api/auth/logout` and clears the local token.
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Clears local auth state after a protected endpoint returns HTTP `401`.
final class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired([
    this.message = 'Your session has expired. Please sign in again.',
  ]);

  final String message;

  @override
  List<Object?> get props => [message];
}
