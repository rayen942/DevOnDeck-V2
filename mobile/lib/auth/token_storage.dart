import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_models.dart';

/// Lecture / écriture du jeton JWT sur l'appareil.
abstract class TokenStorage {
  Future<AuthSession?> read();
  Future<void> write(AuthSession session);
  Future<void> clear();
}

/// Stockage chiffré (Android Keystore) via `flutter_secure_storage`.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';
  static const _roleKey = 'auth_role';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthSession?> read() async {
    final token = await _storage.read(key: _tokenKey);
    final role = UserRole.fromApi(await _storage.read(key: _roleKey));
    if (token == null || token.isEmpty || role == null) return null;
    return AuthSession(token: token, role: role);
  }

  @override
  Future<void> write(AuthSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _roleKey, value: session.role.apiValue);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _roleKey);
  }
}

/// Stockage en mémoire, pour les tests.
class MemoryTokenStorage implements TokenStorage {
  MemoryTokenStorage([this.session]);

  AuthSession? session;

  @override
  Future<AuthSession?> read() async => session;

  @override
  Future<void> write(AuthSession value) async => session = value;

  @override
  Future<void> clear() async => session = null;
}
