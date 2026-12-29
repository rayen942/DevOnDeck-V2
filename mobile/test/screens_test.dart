import 'dart:async';

import 'package:devondeck_mobile/app.dart';
import 'package:devondeck_mobile/app_dependencies.dart';
import 'package:devondeck_mobile/auth/auth_models.dart';
import 'package:devondeck_mobile/auth/token_storage.dart';
import 'package:devondeck_mobile/screens/home_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

Future<void> pumpApp(
  WidgetTester tester,
  AppDependencies deps, {
  GlobalKey<NavigatorState>? navigatorKey,
  Size surfaceSize = const Size(400, 1800),
}) async {
  await tester.binding.setSurfaceSize(surfaceSize);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(DevOnDeckApp(deps: deps, navigatorKey: navigatorKey));
  await tester.pumpAndSettle();
}

/// Ouvre la liste déroulante portant la clé [key] (la clé est sur le champ entier,
/// avec son étiquette : on touche la liste elle-même).
Future<void> openDropdown(WidgetTester tester, Key key) async {
  await tester.tap(
    find.byKey(key).first,
  );
  await tester.pumpAndSettle();
}

/// Page d'accueil → connexion (puis sélection du rôle sur le formulaire si besoin).
Future<void> openLogin(
  WidgetTester tester, {
  UserRole role = UserRole.developpeur,
}) async {
  await tester.tap(find.byKey(const Key('welcome-login')));
  await tester.pumpAndSettle();
  if (role == UserRole.organisation) {
    await tester.tap(find.byKey(const Key('login-role-organisation')));
    await tester.pumpAndSettle();
  }
}

/// Page d'accueil → inscription développeur.
Future<void> openDeveloperSignup(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('welcome-dev')));
  await tester.pumpAndSettle();
}

/// Page d'accueil → inscription organisation.
Future<void> openOrganisationSignup(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('welcome-org')));
  await tester.pumpAndSettle();
}

Future<void> fillDeveloperForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('signup-dev-prenom')), 'Ada');
  await tester.enterText(find.byKey(const Key('signup-dev-nom')), 'Lovelace');
  await openDropdown(tester, const Key('signup-dev-title'));
  await tester.tap(find.text('Développeur Web').last);
  await tester.pumpAndSettle();
  await tester.enterText(
      find.byKey(const Key('signup-dev-email')), 'ada@example.com');
  await tester.enterText(
      find.byKey(const Key('signup-dev-password')), 'Secret123!');
  await tester.enterText(
      find.byKey(const Key('signup-dev-confirmation')), 'Secret123!');
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
}

Future<void> fillOrganisationForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('signup-org-raison')), 'Acme');
  await openDropdown(tester, const Key('signup-org-secteur'));
  await tester.tap(find.text('Développement logiciel').last);
  await tester.pumpAndSettle();
  await tester.enterText(
      find.byKey(const Key('signup-org-email')), 'rh@acme.tn');
  await tester.enterText(
      find.byKey(const Key('signup-org-password')), 'Secret123!');
  await tester.enterText(
      find.byKey(const Key('signup-org-confirmation')), 'Secret123!');
  await tester.tap(find.byType(CheckboxListTile));
  await tester.pump();
}

void main() {
  testWidgets('la navigation organisation expose ses espaces principaux',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var applicationStatus = 'PENDING';
    final deps = buildDeps((request) async {
      if (request.url.path == '/api/auth/me') {
        return jsonResponse({
          'email': 'rh@acme.tn',
          'role': 'ORGANISATION',
        }, 200);
      }
      if (request.url.path == '/api/organisation/applications') {
        return jsonResponse([
          {
            'id': 1,
            'jobOfferId': 10,
            'developerId': 20,
            'developerFirstName': 'Ada',
            'developerLastName': 'Lovelace',
            'developerEmail': 'ada@example.com',
            'offer': 'Développeuse Flutter',
            'appliedAt': '2026-12-20T09:00:00',
            'status': applicationStatus,
          },
          {
            'id': 2,
            'jobOfferId': 11,
            'developerId': 21,
            'developerFirstName': 'Grace',
            'developerLastName': 'Hopper',
            'developerEmail': 'grace@example.com',
            'offer': 'Développeuse Web',
            'appliedAt': '2026-12-21T09:00:00',
            'status': 'ACCEPTED',
          },
        ], 200);
      }
      if (request.method == 'PUT' &&
          request.url.path == '/api/organisation/applications/1/status') {
        applicationStatus = 'ACCEPTED';
        return jsonResponse({'status': 'ACCEPTED'}, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

    await tester.pumpWidget(
      MaterialApp(home: OrganisationHomeScreen(deps: deps)),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('nav-org-dashboard')), findsOneWidget);
    expect(find.byKey(const Key('nav-org-offers')), findsOneWidget);
    expect(find.byKey(const Key('nav-org-applications')), findsOneWidget);
    expect(find.byKey(const Key('nav-org-developers')), findsOneWidget);
    expect(find.byKey(const Key('home-org-profile')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('organisation-bottom-nav')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('nav-org-applications')));
    await tester.pumpAndSettle();

    final navigation = tester.widget<NavigationBar>(
        find.byKey(const Key('organisation-bottom-nav')));
    expect(navigation.selectedIndex, 3);
    expect(find.text('Candidatures reçues'), findsOneWidget);

    await tester.tap(find.byKey(const Key('application-accept-1')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('organisation-bottom-nav')),
        matching: find.text('1'),
      ),
      findsNothing,
    );
  });

  group('inscription développeur (US 1)', () {
    testWidgets('affiche les erreurs sur les champs obligatoires',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps);

      await openDeveloperSignup(tester);
      await tester.tap(find.byKey(const Key('signup-dev-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Le prénom est obligatoire.'), findsOneWidget);
      expect(find.text('Le nom est obligatoire.'), findsOneWidget);
      expect(
          find.text('Le titre professionnel est obligatoire.'), findsOneWidget);
      expect(find.text('L’adresse e-mail est obligatoire.'), findsOneWidget);
      expect(find.text('Le mot de passe est obligatoire.'), findsOneWidget);
      expect(find.text('Vous devez accepter les conditions pour continuer.'),
          findsOneWidget);
    });

    testWidgets(
        'inscription valide : message de succès puis retour à la connexion',
        (tester) async {
      final requests = <String>[];
      final deps = buildDeps((request) async {
        requests.add('${request.method} ${request.url.path}');
        return jsonResponse(
            {'id': 1, 'email': 'ada@example.com', 'role': 'DEVELOPPEUR'}, 201);
      });
      await pumpApp(tester, deps);

      await openDeveloperSignup(tester);
      await fillDeveloperForm(tester);
      await tester.tap(find.byKey(const Key('signup-dev-submit')));
      await tester.pumpAndSettle();

      expect(requests, contains('POST /api/developers/register'));
      expect(find.text('Inscription réussie'), findsOneWidget);

      await tester.tap(find.byKey(const Key('success-action')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login-submit')), findsOneWidget);
    });

    testWidgets('e-mail déjà utilisé : affiche le message du serveur',
        (tester) async {
      final deps = buildDeps((request) async => jsonResponse(
          {'message': 'Un compte existe déjà avec cet e-mail.'}, 409));
      await pumpApp(tester, deps);

      await openDeveloperSignup(tester);
      await fillDeveloperForm(tester);
      await tester.tap(find.byKey(const Key('signup-dev-submit')));
      await tester.pumpAndSettle();

      expect(
          find.text('Un compte existe déjà avec cet e-mail.'), findsOneWidget);
      expect(find.text('Inscription réussie'), findsNothing);
    });
  });

  group('inscription organisation (US 2)', () {
    testWidgets('affiche les erreurs sur les champs obligatoires',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps);

      await openOrganisationSignup(tester);
      await tester.tap(find.byKey(const Key('signup-org-submit')));
      await tester.pumpAndSettle();

      expect(find.text('La raison sociale est obligatoire.'), findsOneWidget);
      expect(
          find.text('Le secteur d’activité est obligatoire.'), findsOneWidget);
      expect(find.text('L’adresse e-mail est obligatoire.'), findsOneWidget);
      expect(find.text('Vous devez accepter les conditions pour continuer.'),
          findsOneWidget);
    });

    testWidgets('inscription valide : message de succès', (tester) async {
      final requests = <String>[];
      final deps = buildDeps((request) async {
        requests.add('${request.method} ${request.url.path}');
        return jsonResponse(
            {'id': 1, 'email': 'rh@acme.tn', 'role': 'ORGANISATION'}, 201);
      });
      await pumpApp(tester, deps);

      await openOrganisationSignup(tester);
      await fillOrganisationForm(tester);
      await tester.tap(find.byKey(const Key('signup-org-submit')));
      await tester.pumpAndSettle();

      expect(requests, contains('POST /api/organisations/register'));
      expect(find.text('Organisation créée'), findsOneWidget);
    });
  });

  group('connexion et redirection selon le rôle (US 3)', () {
    Future<http.Response> Function(http.Request) server(
        {required String role}) {
      return (request) async {
        switch (request.url.path) {
          case '/api/developers/login':
          case '/api/organisations/login':
            if (request.body.contains('mauvais')) {
              return jsonResponse(
                  {'message': 'E-mail ou mot de passe incorrect.'}, 401);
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
            return jsonResponse(
                {'email': 'ada@example.com', 'role': role}, 200);
          case '/api/developers/me':
            return jsonResponse({
              'id': 1,
              'profileId': 8,
              'prenom': 'Ada',
              'nom': 'Lovelace',
              'email': 'ada@example.com',
            }, 200);
          case '/api/organisation/session':
            return jsonResponse({
              'raisonSociale': 'ACME Recrutement',
              'secteur': 'Développement logiciel',
              'ville': 'Tunis',
              'email': 'rh@acme.tn',
              'siteWeb': null,
            }, 200);
        }
        return jsonResponse({'message': 'Introuvable.'}, 404);
      };
    }

    testWidgets('champs vides : messages de validation', (tester) async {
      final deps = buildDeps(server(role: 'DEVELOPPEUR'));
      await pumpApp(tester, deps);
      await openLogin(tester);

      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('L’adresse e-mail est obligatoire.'), findsOneWidget);
      expect(find.text('Le mot de passe est obligatoire.'), findsOneWidget);
    });

    testWidgets('se souvenir de moi est désactivé par défaut', (tester) async {
      final deps = buildDeps(server(role: 'DEVELOPPEUR'));
      await pumpApp(tester, deps);
      await openLogin(tester);

      final rememberCheckbox = tester.widget<Checkbox>(
        find.descendant(
          of: find.byKey(const Key('login-remember')),
          matching: find.byType(Checkbox),
        ),
      );
      expect(rememberCheckbox.value, isFalse);
    });

    testWidgets(
        'identifiants invalides : message d’erreur, on reste sur la connexion',
        (tester) async {
      final deps = buildDeps(server(role: 'DEVELOPPEUR'));
      await pumpApp(tester, deps);
      await openLogin(tester);

      await tester.enterText(
          find.byKey(const Key('login-email')), 'ada@example.com');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'mauvais');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);
      expect(find.byKey(const Key('login-submit')), findsOneWidget);
    });

    testWidgets('développeur : redirigé vers l’espace développeur',
        (tester) async {
      final deps = buildDeps(server(role: 'DEVELOPPEUR'));
      await pumpApp(tester, deps);
      await openLogin(tester);

      await tester.enterText(
          find.byKey(const Key('login-email')), 'ada@example.com');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'Secret123!');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Espace développeur'), findsOneWidget);
      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.byKey(const Key('developer-home-name')), findsOneWidget);
      expect(find.byKey(const Key('home-email')), findsOneWidget);
      expect(find.text('Espace organisation'), findsNothing);
    });

    testWidgets('organisation : redirigée vers l’espace organisation',
        (tester) async {
      final deps = buildDeps(server(role: 'ORGANISATION'));
      await pumpApp(tester, deps);
      await openLogin(tester, role: UserRole.organisation);
      await tester.enterText(
          find.byKey(const Key('login-email')), 'rh@acme.tn');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'Secret123!');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Espace organisation'), findsOneWidget);
      expect(find.text('ACME Recrutement'), findsOneWidget);
      expect(find.byKey(const Key('organisation-home-name')), findsOneWidget);
      expect(find.text('Espace développeur'), findsNothing);
    });

    testWidgets('jeton enregistré mais expiré : écran de connexion',
        (tester) async {
      final storage = MemoryTokenStorage(
        AuthSession(
            token: fakeJwt(expiry: oneHourAgo()), role: UserRole.developpeur),
      );
      final deps = buildDeps(server(role: 'DEVELOPPEUR'), storage: storage);
      await pumpApp(tester, deps);

      expect(find.byKey(const Key('welcome-login')), findsOneWidget);
      expect(find.text('Espace développeur'), findsNothing);
    });

    testWidgets('jeton refusé par le serveur (401) : retour à la connexion',
        (tester) async {
      final storage = MemoryTokenStorage(
        AuthSession(
            token: fakeJwt(expiry: inOneHour()), role: UserRole.developpeur),
      );
      final deps = buildDeps(
        (request) async => jsonResponse({'message': 'Jeton invalide.'}, 401),
        storage: storage,
      );
      await pumpApp(tester, deps);

      expect(find.byKey(const Key('welcome-login')), findsOneWidget);
      expect(storage.session, isNull);
    });
  });

  group('déconnexion et navigation protégée (US 4)', () {
    AppDependencies loggedInDeps(
        MemoryTokenStorage storage, List<String> calls) {
      return buildDeps((request) async {
        calls.add('${request.method} ${request.url.path}');
        switch (request.url.path) {
          case '/api/auth/me':
            return jsonResponse(
                {'email': 'ada@example.com', 'role': 'DEVELOPPEUR'}, 200);
          case '/api/auth/logout':
            return http.Response('', 204);
        }
        return jsonResponse({'message': 'Introuvable.'}, 404);
      }, storage: storage);
    }

    testWidgets('le bouton de déconnexion ramène à l’écran de connexion',
        (tester) async {
      final storage = MemoryTokenStorage(
        AuthSession(
            token: fakeJwt(expiry: inOneHour()), role: UserRole.developpeur),
      );
      final calls = <String>[];
      final deps = loggedInDeps(storage, calls);
      await pumpApp(tester, deps);
      expect(find.text('Espace développeur'), findsOneWidget);

      await tester.tap(find.byKey(const Key('logout-button')));
      await tester.pumpAndSettle();

      expect(calls, contains('POST /api/auth/logout'));
      expect(find.byKey(const Key('welcome-login')), findsOneWidget);
      expect(find.text('Espace développeur'), findsNothing);
      expect(storage.session, isNull);
    });

    testWidgets('les écrans réservés empilés sont retirés après la déconnexion',
        (tester) async {
      final storage = MemoryTokenStorage(
        AuthSession(
            token: fakeJwt(expiry: inOneHour()), role: UserRole.developpeur),
      );
      final deps = loggedInDeps(storage, <String>[]);
      final navigatorKey = GlobalKey<NavigatorState>();
      await pumpApp(tester, deps, navigatorKey: navigatorKey);

      navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Écran réservé'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('Écran réservé'), findsOneWidget);

      unawaited(deps.auth.logout());
      await tester.pumpAndSettle();

      expect(find.text('Écran réservé'), findsNothing);
      expect(find.byKey(const Key('welcome-login')), findsOneWidget);
      expect(navigatorKey.currentState!.canPop(), isFalse);
    });
  });

  group('présentation identique au site web', () {
    testWidgets(
        'accueil et inscription restent utilisables sur un écran étroit',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps, surfaceSize: const Size(320, 720));

      expect(tester.takeException(), isNull, reason: 'home layout at 320px');
      await tester.ensureVisible(find.byKey(const Key('welcome-dev')));
      await openDeveloperSignup(tester);

      expect(tester.takeException(), isNull, reason: 'signup layout at 320px');
      expect(find.byKey(const Key('signup-dev-prenom')), findsOneWidget);
      expect(find.byKey(const Key('signup-dev-submit')), findsOneWidget);
    });

    testWidgets('page d’accueil : accroche et boutons d’inscription',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps);

      expect(find.text('Pourquoi DevOnDeck ?'), findsOneWidget);
      expect(find.text('Comment ça marche'), findsOneWidget);
      expect(find.byKey(const Key('welcome-dev')), findsOneWidget);
      expect(find.byKey(const Key('welcome-org')), findsOneWidget);
      expect(find.byKey(const Key('welcome-signup')), findsOneWidget);
      expect(find.byKey(const Key('welcome-login')), findsOneWidget);
    });

    testWidgets('l’inscription bascule entre développeur et organisation',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps);
      await openDeveloperSignup(tester);

      expect(find.text('S’inscrire en tant que'), findsOneWidget);
      expect(find.byKey(const Key('signup-role-developer')), findsOneWidget);
      expect(find.byKey(const Key('signup-role-organisation')), findsOneWidget);
      expect(find.byKey(const Key('signup-dev-prenom')), findsOneWidget);

      await tester.tap(find.byKey(const Key('signup-role-organisation')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('signup-org-raison')), findsOneWidget);
      expect(find.byKey(const Key('signup-dev-prenom')), findsNothing);

      await tester.tap(find.byKey(const Key('signup-role-developer')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('signup-dev-prenom')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('le bouton S’inscrire de l’en-tête ouvre l’inscription',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps, surfaceSize: const Size(320, 720));

      final signupButton = tester.widget<FilledButton>(
        find.byKey(const Key('welcome-signup')),
      );
      expect(signupButton.child, isA<Text>());
      expect((signupButton.child as Text).data, 'S’inscrire');

      await tester.tap(find.byKey(const Key('welcome-signup')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('signup-dev-prenom')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'connexion : le sélecteur au-dessus du formulaire bascule entre développeur et organisation',
        (tester) async {
      final deps = buildDeps(
        (request) async =>
            jsonResponse({'message': 'E-mail ou mot de passe incorrect.'}, 401),
      );
      await pumpApp(tester, deps, surfaceSize: const Size(320, 900));
      await openLogin(tester);

      expect(find.text('Se connecter en tant que'), findsOneWidget);
      expect(find.byKey(const Key('login-role-developer')), findsOneWidget);
      expect(find.byKey(const Key('login-role-organisation')), findsOneWidget);
      expect(find.text('Content de vous revoir'), findsOneWidget);
      expect(find.text('Connectez-vous à votre espace développeur.'),
          findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'login layout at 320px');

      await tester.enterText(
          find.byKey(const Key('login-email')), 'ada@example.com');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'mauvais');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login-role-organisation')));
      await tester.pumpAndSettle();

      expect(find.text('Connexion organisation'), findsOneWidget);
      expect(find.text('Adresse e-mail professionnelle'), findsOneWidget);
      expect(find.text('E-mail ou mot de passe incorrect.'), findsNothing);
      expect(tester.takeException(), isNull,
          reason: 'organisation login layout at 320px');

      await tester.tap(find.byKey(const Key('login-role-developer')));
      await tester.pumpAndSettle();
      expect(find.text('Content de vous revoir'), findsOneWidget);

      await tester.tap(find.byKey(const Key('login-role-organisation')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('login-signup')));
      await tester.tap(find.byKey(const Key('login-signup')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('signup-org-submit')), findsOneWidget);
    });

    testWidgets(
        'inscription : la barre de force du mot de passe suit la saisie',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps);
      await openDeveloperSignup(tester);

      expect(find.byKey(const Key('password-strength-label')), findsNothing);

      await tester.enterText(
          find.byKey(const Key('signup-dev-password')), 'abc');
      await tester.pump();
      expect(find.text('Force du mot de passe : Faible'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('signup-dev-password')), 'Secret123!');
      await tester.pump();
      expect(find.text('Force du mot de passe : Fort'), findsOneWidget);
    });

    testWidgets('inscription : le lien « Connectez-vous » ouvre la connexion',
        (tester) async {
      final deps =
          buildDeps((request) async => throw StateError('aucun appel attendu'));
      await pumpApp(tester, deps);
      await openDeveloperSignup(tester);

      await tester.tap(find.byKey(const Key('signup-dev-login')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login-submit')), findsOneWidget);
    });
  });
}
