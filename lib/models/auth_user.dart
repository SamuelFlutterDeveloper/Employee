import 'package:equatable/equatable.dart';

/// Authenticated management account returned by `/api/management/register`,
/// `/api/management/login`, and `/api/management/profile`.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.username,
    required this.email,
    this.isActive = true,
  });

  final String id;
  final String username;
  final String email;
  final bool isActive;

  /// Friendly display label for greetings and headers.
  String get displayName => username;

  /// Up to two uppercase initials for the profile avatar badge.
  String get initials {
    final clean = username.trim();
    if (clean.isEmpty) return '?';
    final parts = clean
        .split(RegExp(r'[\s._-]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return clean.length >= 2
        ? clean.substring(0, 2).toUpperCase()
        : clean[0].toUpperCase();
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      username: (json['username'] as String? ?? '').trim(),
      email: (json['email'] as String? ?? '').trim(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
    );
  }

  @override
  List<Object?> get props => [id, username, email, isActive];
}

/// Response payload returned by `POST /api/management/login`.
class AuthSession extends Equatable {
  const AuthSession({
    required this.token,
    required this.user,
    this.message,
  });

  final String token;
  final AuthUser user;
  final String? message;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final token = (json['token'] as String? ?? '').trim();
    final rawManagement = json['management'];
    if (token.isEmpty || rawManagement is! Map) {
      throw const FormatException(
        'Missing token or management object in login response.',
      );
    }
    return AuthSession(
      token: token,
      message: (json['message'] as String?)?.trim(),
      user: AuthUser.fromJson(
        rawManagement.map((k, v) => MapEntry(k.toString(), v)),
      ),
    );
  }

  @override
  List<Object?> get props => [token, user, message];
}

/// Response payload returned by `POST /api/management/register`.
class RegisterResult extends Equatable {
  const RegisterResult({
    required this.user,
    required this.message,
  });

  final AuthUser user;
  final String message;

  factory RegisterResult.fromJson(Map<String, dynamic> json) {
    final rawManagement = json['management'];
    if (rawManagement is! Map) {
      throw const FormatException(
        'Missing management object in register response.',
      );
    }
    final rawMessage = (json['message'] as String? ?? '').trim();
    return RegisterResult(
      user: AuthUser.fromJson(
        rawManagement.map((k, v) => MapEntry(k.toString(), v)),
      ),
      message: rawMessage.isNotEmpty
          ? rawMessage
          : 'Management account created successfully',
    );
  }

  @override
  List<Object?> get props => [user, message];
}
