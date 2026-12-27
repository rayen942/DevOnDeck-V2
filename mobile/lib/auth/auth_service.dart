import '../core/api_client.dart';
import 'auth_models.dart';

/// Appels à l'API d'authentification existante (aucun changement backend).
class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  /// US 1 : `POST /api/developers/register`.
  Future<void> registerDeveloper({
    required String prenom,
    required String nom,
    required String title,
    String? city,
    required String email,
    required String password,
    required bool terms,
  }) async {
    await _api.post(
      '/api/developers/register',
      body: {
        'prenom': prenom.trim(),
        'nom': nom.trim(),
        'title': title.trim(),
        'city': _blankToNull(city),
        'email': email.trim(),
        'password': password,
        'terms': terms,
      },
      fallbackMessage: 'Impossible de créer le compte.',
    );
  }

  /// US 2 : `POST /api/organisations/register`.
  Future<void> registerOrganisation({
    required String raisonSociale,
    required String secteur,
    String? ville,
    String? siteWeb,
    required String email,
    required String password,
    required String confirmation,
    required bool terms,
  }) async {
    await _api.post(
      '/api/organisations/register',
      body: {
        'raisonSociale': raisonSociale.trim(),
        'secteur': secteur.trim(),
        'ville': _blankToNull(ville),
        'siteWeb': _blankToNull(siteWeb),
        'email': email.trim(),
        'password': password,
        'confirmation': confirmation,
        'terms': terms,
      },
      fallbackMessage: 'Impossible de créer le compte organisation.',
    );
  }

  /// US 3 : connexion e-mail / mot de passe, qui renvoie un JWT.
  Future<AuthSession> login(UserRole role, String email, String password) async {
    final result = await _api.post(
      role.loginPath,
      body: {'email': email.trim(), 'password': password},
      fallbackMessage: 'Connexion impossible.',
    );
    if (result is! Map) {
      throw ApiException('La réponse de connexion est incomplète.');
    }
    final token = result['token'];
    final responseRole = UserRole.fromApi(result['role'] as String?);
    if (token is! String || token.isEmpty || responseRole == null) {
      throw ApiException('La réponse de connexion est incomplète.');
    }
    return AuthSession(token: token, role: responseRole);
  }

  /// Appel protégé : `GET /api/auth/me` (envoie le jeton Bearer).
  Future<CurrentUser> currentUser() async {
    final result = await _api.get(
      '/api/auth/me',
      authenticated: true,
      fallbackMessage: 'Impossible de charger votre compte.',
    );
    if (result is! Map || result['email'] is! String) {
      throw ApiException('Impossible de charger votre compte.');
    }
    return CurrentUser(
      email: result['email'] as String,
      role: UserRole.fromApi(result['role'] as String?),
    );
  }

  /// US 4 : `POST /api/auth/logout` révoque le jeton côté serveur.
  Future<void> logout() async {
    await _api.post(
      '/api/auth/logout',
      authenticated: true,
      fallbackMessage: 'Impossible de confirmer la déconnexion.',
    );
  }

  static String? _blankToNull(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }
}
