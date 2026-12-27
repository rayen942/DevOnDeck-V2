import '../core/jwt.dart';

enum UserRole {
  developpeur,
  organisation;

  /// Valeur du rôle dans l'API et dans le JWT.
  String get apiValue => this == UserRole.developpeur ? 'DEVELOPPEUR' : 'ORGANISATION';

  String get label => this == UserRole.developpeur ? 'Développeur' : 'Organisation';

  String get loginPath =>
      this == UserRole.developpeur ? '/api/developers/login' : '/api/organisations/login';

  static UserRole? fromApi(String? value) {
    switch (value) {
      case 'DEVELOPPEUR':
        return UserRole.developpeur;
      case 'ORGANISATION':
        return UserRole.organisation;
      default:
        return null;
    }
  }
}

/// Session ouverte : jeton JWT + rôle.
class AuthSession {
  const AuthSession({required this.token, required this.role});

  final String token;
  final UserRole role;

  DateTime? get expiresAt => jwtExpiry(token);

  /// Un jeton sans date d'expiration lisible est considéré comme expiré.
  bool isExpiredAt(DateTime now) {
    final expiry = expiresAt;
    return expiry == null || !expiry.isAfter(now);
  }
}

/// Compte connecté, tel que renvoyé par `GET /api/auth/me`.
class CurrentUser {
  const CurrentUser({required this.email, required this.role});

  final String email;
  final UserRole? role;
}
