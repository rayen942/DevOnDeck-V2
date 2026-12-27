import 'package:devondeck_mobile/auth/auth_controller.dart';
import 'package:devondeck_mobile/auth/auth_models.dart';
import 'package:devondeck_mobile/auth/token_storage.dart';
import 'package:devondeck_mobile/core/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  late List<http.Request> requests;

  setUp(() {
    requests = [];
  });

  /// Faux serveur : connexion, /me protégé et déconnexion.
  Future<http.Response> Function(http.Request) server({
    int meStatus = 200,
    bool logoutFails = false,
    String role = 'DEVELOPPEUR',
  }) {
    return (request) async {
      requests.add(request);
      switch (request.url.path) {
        case '/api/developers/login':
        case '/api/organisations/login':
          if (request.body.contains('mauvais')) {
            return jsonResponse({'message': 'E-mail ou mot de passe incorrect.'}, 401);
          }
          return jsonResponse({
            'id': 1,
            'email': 'ada@example.com',
            'role': role,
            'token': fakeJwt(expiry: inOneHour(), role: role),
            'tokenType': 'Bearer',
            'expiresIn': 3600,
          }, 200);
        case '/api/auth/me':
          if (meStatus != 200) return jsonResponse({'message': 'Jeton invalide.'}, meStatus);
          return jsonResponse({'email': 'ada@example.com', 'role': role}, 200);
        case '/api/auth/logout':
          if (logoutFails) throw Exception('serveur injoignable');
          return http.Response('', 204);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    };
  }

  group('restauration de la session au démarrage', () {
    test('aucune session enregistrée : non connecté', () async {
      final deps = buildDeps(server());
      await deps.auth.restore();
      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(deps.auth.session, isNull);
    });

    test('jeton valide : connecté avec le bon rôle', () async {
      final token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');
      final storage = MemoryTokenStorage(AuthSession(token: token, role: UserRole.organisation));
      final deps = buildDeps(server(), storage: storage);

      await deps.auth.restore();

      expect(deps.auth.status, AuthStatus.authenticated);
      expect(deps.auth.session?.role, UserRole.organisation);
      expect(deps.api.token, token);
    });

    test('jeton expiré : non connecté et jeton supprimé', () async {
      final storage = MemoryTokenStorage(
        AuthSession(token: fakeJwt(expiry: oneHourAgo()), role: UserRole.developpeur),
      );
      final deps = buildDeps(server(), storage: storage);

      await deps.auth.restore();

      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(storage.session, isNull);
      expect(deps.api.token, isNull);
    });

    test('jeton illisible : traité comme expiré', () async {
      final storage = MemoryTokenStorage(
        const AuthSession(token: 'pas-un-jwt', role: UserRole.developpeur),
      );
      final deps = buildDeps(server(), storage: storage);

      await deps.auth.restore();

      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(storage.session, isNull);
    });
  });

  group('connexion', () {
    test('identifiants valides : session ouverte et jeton stocké', () async {
      final storage = MemoryTokenStorage();
      final deps = buildDeps(server(), storage: storage);
      await deps.auth.restore();

      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');

      expect(deps.auth.status, AuthStatus.authenticated);
      expect(deps.auth.session?.role, UserRole.developpeur);
      expect(storage.session?.token, deps.auth.session?.token);
      expect(deps.api.token, isNotNull);
    });

    test('identifiants invalides : erreur et aucune session', () async {
      final storage = MemoryTokenStorage();
      final deps = buildDeps(server(), storage: storage);
      await deps.auth.restore();

      await expectLater(
        deps.auth.login(UserRole.developpeur, 'ada@example.com', 'mauvais'),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'E-mail ou mot de passe incorrect.')),
      );

      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(storage.session, isNull);
      expect(deps.api.token, isNull);
    });

    test('« Se souvenir de moi » décoché : session ouverte mais jeton non enregistré', () async {
      final storage = MemoryTokenStorage();
      final deps = buildDeps(server(), storage: storage);
      await deps.auth.restore();

      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!', remember: false);

      expect(deps.auth.status, AuthStatus.authenticated);
      expect(deps.api.token, isNotNull);
      expect(storage.session, isNull);
    });

    test('connexion organisation : rôle organisation', () async {
      final deps = buildDeps(server(role: 'ORGANISATION'));
      await deps.auth.restore();

      await deps.auth.login(UserRole.organisation, 'rh@acme.tn', 'Secret123!');

      expect(deps.auth.session?.role, UserRole.organisation);
    });
  });

  group('requêtes protégées', () {
    test('le jeton est envoyé dans l’en-tête Authorization', () async {
      final deps = buildDeps(server());
      await deps.auth.restore();
      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');

      final user = await deps.authService.currentUser();

      expect(user.email, 'ada@example.com');
      final meRequest = requests.firstWhere((r) => r.url.path == '/api/auth/me');
      expect(meRequest.headers['Authorization'], 'Bearer ${deps.auth.session!.token}');
    });

    test('la requête de connexion n’envoie pas de jeton', () async {
      final deps = buildDeps(server());
      await deps.auth.restore();
      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');

      final loginRequest = requests.firstWhere((r) => r.url.path == '/api/developers/login');
      expect(loginRequest.headers.containsKey('Authorization'), isFalse);
    });

    test('sans jeton : aucune requête et session expirée', () async {
      final deps = buildDeps(server());
      await deps.auth.restore();

      await expectLater(
        deps.authService.currentUser(),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', sessionExpiredMessage)),
      );
      expect(requests, isEmpty);
    });

    test('jeton expiré côté serveur (401) : la session est fermée', () async {
      final storage = MemoryTokenStorage();
      final deps = buildDeps(server(meStatus: 401), storage: storage);
      await deps.auth.restore();
      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');
      expect(deps.auth.status, AuthStatus.authenticated);

      await expectLater(
        deps.authService.currentUser(),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', sessionExpiredMessage)),
      );

      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(storage.session, isNull);
      expect(deps.api.token, isNull);
    });
  });

  group('déconnexion (US 4)', () {
    test('révoque le jeton, supprime le jeton local et réinitialise l’état', () async {
      final storage = MemoryTokenStorage();
      final deps = buildDeps(server(), storage: storage);
      await deps.auth.restore();
      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');
      final token = deps.auth.session!.token;

      await deps.auth.logout();

      final logoutRequest = requests.firstWhere((r) => r.url.path == '/api/auth/logout');
      expect(logoutRequest.method, 'POST');
      expect(logoutRequest.headers['Authorization'], 'Bearer $token');
      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(deps.auth.session, isNull);
      expect(storage.session, isNull);
      expect(deps.api.token, isNull);
    });

    test('serveur injoignable : la déconnexion locale a quand même lieu', () async {
      final storage = MemoryTokenStorage();
      final deps = buildDeps(server(logoutFails: true), storage: storage);
      await deps.auth.restore();
      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');

      await deps.auth.logout();

      expect(deps.auth.status, AuthStatus.unauthenticated);
      expect(storage.session, isNull);
    });

    test('après la déconnexion, un appel protégé est refusé sans requête réseau', () async {
      final deps = buildDeps(server());
      await deps.auth.restore();
      await deps.auth.login(UserRole.developpeur, 'ada@example.com', 'Secret123!');
      await deps.auth.logout();
      requests.clear();

      await expectLater(
        deps.authService.currentUser(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
      );
      expect(requests, isEmpty);
    });
  });
}
