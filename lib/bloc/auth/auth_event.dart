import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// Checks for a saved JWT token on startup and validates it with
/// `GET /api/management/profile`.
final class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Submits username and password to `POST /api/management/login`.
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

/// Submits management account fields to `POST /api/management/register`.
final class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.username,
    required this.email,
    required this.password,
  });

  final String username;
  final String email;
  final String password;

  @override
  List<Object?> get props => [username, email, password];
}

/// Clears any displayed auth banner message and field-level validation errors.
final class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();
}

/// Clears the saved management JWT token and returns to sign in.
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
