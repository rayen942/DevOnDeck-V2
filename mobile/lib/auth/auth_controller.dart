import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import 'auth_models.dart';
import 'auth_service.dart';
import 'token_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// État de la session de l'application : qui est connecté, avec quel rôle.
/// L'interface s'adapte automatiquement à [status] (voir `DevOnDeckApp`).
class AuthController extends ChangeNotifier {
  AuthController({
    required AuthService service,
    required TokenStorage storage,
    required ApiClient api,
    DateTime Function()? clock,
  })  : _service = service,
        _storage = storage,
        _api = api,
        _clock = clock ?? DateTime.now {
    // Un 401 sur un appel protégé (jeton expiré ou révoqué) ferme la session.
    _api.onUnauthorized = _handleUnauthorized;
  }

  final AuthService _service;
  final TokenStorage _storage;
  final ApiClient _api;
  final DateTime Function() _clock;

  AuthStatus _status = AuthStatus.unknown;
  AuthSession? _session;
  bool _loggingOut = false;

  AuthStatus get status => _status;
  AuthSession? get session => _session;

  /// Au démarrage : reprend la session enregistrée si le jeton n'est pas expiré.
  Future<void> restore() async {
    AuthSession? stored;
    try {
      stored = await _storage.read();
    } catch (_) {
      stored = null;
    }
    if (stored == null || stored.isExpiredAt(_clock())) {
      await _clearSession();
      return;
    }
    _openSession(stored);
  }

  /// Connexion : les erreurs ([ApiException]) sont renvoyées à l'écran.
  ///
  /// Avec [remember] à faux (« Se souvenir de moi » décoché), le jeton reste
  /// seulement en mémoire : il disparaît quand l'application est fermée.
  Future<void> login(
    UserRole role,
    String email,
    String password, {
    bool remember = true,
  }) async {
    final session = await _service.login(role, email, password);
    if (remember) {
      await _storage.write(session);
    } else {
      await _storage.clear();
    }
    _openSession(session);
  }

  /// Déconnexion : révoque le jeton côté serveur (si possible), puis supprime
  /// le jeton local et réinitialise l'état. La déconnexion locale a toujours lieu.
  Future<void> logout() async {
    if (_loggingOut) return;
    _loggingOut = true;
    try {
      if (_session != null) {
        await _service.logout();
      }
    } catch (_) {
      // Serveur injoignable ou jeton déjà expiré : on se déconnecte quand même.
    } finally {
      await _clearSession();
      _loggingOut = false;
    }
  }

  void _handleUnauthorized() {
    if (_status == AuthStatus.authenticated && !_loggingOut) {
      _clearSession();
    }
  }

  void _openSession(AuthSession session) {
    _session = session;
    _api.token = session.token;
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> _clearSession() async {
    _api.token = null;
    _session = null;
    _status = AuthStatus.unauthenticated;
    try {
      await _storage.clear();
    } catch (_) {
      // Rien de plus à faire : l'état en mémoire est déjà réinitialisé.
    }
    notifyListeners();
  }
}
