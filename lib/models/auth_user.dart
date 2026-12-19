import 'package:equatable/equatable.dart';

/// Authenticated user profile returned by `/api/auth/login` and `/api/auth/me`.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
  });

  final int id;
  final String name;
  final String username;
  final String email;

  /// Up to two uppercase initials for the profile avatar badge.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) {
      return username.isNotEmpty ? username[0].toUpperCase() : '?';
    }
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String? ?? '').trim(),
      username: (json['username'] as String? ?? '').trim(),
      email: (json['email'] as String? ?? '').trim(),
    );
  }

  @override
  List<Object?> get props => [id, name, username, email];
}

/// Login payload returned by `POST /api/auth/login`.
class AuthSession extends Equatable {
  const AuthSession({
    required this.token,
    required this.user,
  });

  final String token;
  final AuthUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Missing data envelope in login response.');
    }
    final token = (data['token'] as String? ?? '').trim();
    final userJson = data['user'];
    if (token.isEmpty || userJson is! Map<String, dynamic>) {
      throw const FormatException('Invalid token or user in login response.');
    }
    return AuthSession(
      token: token,
      user: AuthUser.fromJson(userJson),
    );
  }

  @override
  List<Object?> get props => [token, user];
}
