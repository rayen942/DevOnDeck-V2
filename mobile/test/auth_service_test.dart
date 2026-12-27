import 'dart:convert';

import 'package:devondeck_mobile/auth/auth_models.dart';
import 'package:devondeck_mobile/core/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  group('inscription développeur (US 1)', () {
    test('envoie les données nettoyées à POST /api/developers/register', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({'id': 1, 'email': 'ada@example.com', 'role': 'DEVELOPPEUR'}, 201);
      });

      await deps.authService.registerDeveloper(
        prenom: ' Ada ',
        nom: 'Lovelace',
        title: 'Développeur Web',
        city: '',
        email: ' ada@example.com ',
        password: 'Secret123!',
        terms: true,
      );

      expect(captured.method, 'POST');
      expect(captured.url.toString(), 'http://test/api/developers/register');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['prenom'], 'Ada');
      expect(body['nom'], 'Lovelace');
      expect(body['title'], 'Développeur Web');
      expect(body['city'], isNull);
      expect(body['email'], 'ada@example.com');
      expect(body['password'], 'Secret123!');
      expect(body['terms'], true);
    });

    test('e-mail déjà utilisé (409) : renvoie le message du serveur', () async {
      final deps = buildDeps((request) async =>
          jsonResponse({'message': 'Un compte existe déjà avec cet e-mail.'}, 409));

      await expectLater(
        deps.authService.registerDeveloper(
          prenom: 'Ada',
          nom: 'Lovelace',
          title: 'Développeur Web',
          email: 'ada@example.com',
          password: 'Secret123!',
          terms: true,
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'Un compte existe déjà avec cet e-mail.')
            .having((e) => e.statusCode, 'statusCode', 409)),
      );
    });

    test('erreur de validation (400) : renvoie le premier message de champ', () async {
      final deps = buildDeps((request) async => jsonResponse({
            'message': 'Les données du formulaire sont invalides.',
            'fields': {'email': 'Saisissez une adresse e-mail valide.'},
          }, 400));

      await expectLater(
        deps.authService.registerDeveloper(
          prenom: 'Ada',
          nom: 'Lovelace',
          title: 'Développeur Web',
          email: 'ada',
          password: 'Secret123!',
          terms: true,
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'Saisissez une adresse e-mail valide.')),
      );
    });

    test('serveur injoignable : message réseau', () async {
      final deps = buildDeps((request) async => throw Exception('connexion refusée'));

      await expectLater(
        deps.authService.registerDeveloper(
          prenom: 'Ada',
          nom: 'Lovelace',
          title: 'Développeur Web',
          email: 'ada@example.com',
          password: 'Secret123!',
          terms: true,
        ),
        throwsA(isA<ApiException>().having((e) => e.message, 'message', networkErrorMessage)),
      );
    });
  });

  group('inscription organisation (US 2)', () {
    test('envoie les données à POST /api/organisations/register', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({'id': 1, 'email': 'rh@acme.tn', 'role': 'ORGANISATION'}, 201);
      });

      await deps.authService.registerOrganisation(
        raisonSociale: ' Acme ',
        secteur: 'Développement logiciel',
        ville: 'Tunis',
        siteWeb: '',
        email: 'rh@acme.tn',
        password: 'Secret123!',
        confirmation: 'Secret123!',
        terms: true,
      );

      expect(captured.url.toString(), 'http://test/api/organisations/register');
      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body['raisonSociale'], 'Acme');
      expect(body['secteur'], 'Développement logiciel');
      expect(body['ville'], 'Tunis');
      expect(body['siteWeb'], isNull);
      expect(body['confirmation'], 'Secret123!');
      expect(body['terms'], true);
    });

    test('e-mail déjà utilisé (409)', () async {
      final deps = buildDeps((request) async =>
          jsonResponse({'message': 'Un compte existe déjà avec cet e-mail.'}, 409));

      await expectLater(
        deps.authService.registerOrganisation(
          raisonSociale: 'Acme',
          secteur: 'Autre',
          email: 'rh@acme.tn',
          password: 'Secret123!',
          confirmation: 'Secret123!',
          terms: true,
        ),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'Un compte existe déjà avec cet e-mail.')),
      );
    });
  });

  group('connexion (US 3)', () {
    test('développeur : appelle /api/developers/login et renvoie le jeton et le rôle', () async {
      late http.Request captured;
      final token = fakeJwt(expiry: inOneHour());
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({
          'id': 1,
          'email': 'ada@example.com',
          'role': 'DEVELOPPEUR',
          'token': token,
          'tokenType': 'Bearer',
          'expiresIn': 3600,
        }, 200);
      });

      final session = await deps.authService.login(UserRole.developpeur, ' ada@example.com ', 'Secret123!');

      expect(captured.url.toString(), 'http://test/api/developers/login');
      expect(jsonDecode(captured.body), {'email': 'ada@example.com', 'password': 'Secret123!'});
      expect(session.token, token);
      expect(session.role, UserRole.developpeur);
    });

    test('organisation : appelle /api/organisations/login', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({
          'id': 2,
          'email': 'rh@acme.tn',
          'role': 'ORGANISATION',
          'token': fakeJwt(expiry: inOneHour(), role: 'ORGANISATION'),
          'tokenType': 'Bearer',
          'expiresIn': 3600,
        }, 200);
      });

      final session = await deps.authService.login(UserRole.organisation, 'rh@acme.tn', 'Secret123!');

      expect(captured.url.path, '/api/organisations/login');
      expect(session.role, UserRole.organisation);
    });

    test('identifiants invalides (401) : message du serveur', () async {
      final deps = buildDeps((request) async =>
          jsonResponse({'message': 'E-mail ou mot de passe incorrect.'}, 401));

      await expectLater(
        deps.authService.login(UserRole.developpeur, 'ada@example.com', 'mauvais'),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'E-mail ou mot de passe incorrect.')),
      );
    });

    test('réponse incomplète : erreur claire', () async {
      final deps = buildDeps((request) async => jsonResponse({'email': 'ada@example.com'}, 200));

      await expectLater(
        deps.authService.login(UserRole.developpeur, 'ada@example.com', 'Secret123!'),
        throwsA(isA<ApiException>()
            .having((e) => e.message, 'message', 'La réponse de connexion est incomplète.')),
      );
    });
  });
}
