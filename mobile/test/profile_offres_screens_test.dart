import 'dart:convert';

import 'package:devondeck_mobile/profile/developer_profile_service.dart';
import 'package:devondeck_mobile/screens/developer_profile_screen.dart';
import 'package:devondeck_mobile/screens/profile_career_screen.dart';
import 'package:devondeck_mobile/screens/offres_screen.dart';
import 'package:devondeck_mobile/theme.dart';
import 'package:devondeck_mobile/widgets/form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  testWidgets(
      'ajoute une compétence avec son type sélectionné dans le formulaire',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Map<String, dynamic>? addedSkillBody;
    final deps = buildDeps((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/profiles/8/skills':
          return jsonResponse([], 200);
        case 'PUT /api/profiles/8/skills':
          addedSkillBody = jsonDecode(request.body) as Map<String, dynamic>;
          return jsonResponse({
            'id': 12,
            'name': addedSkillBody!['name'],
            'type': addedSkillBody!['type'],
          }, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ProfileSkillsScreen(
                profileId: 8,
                service: deps.profileService,
                embedded: true,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final inputRow = find.ancestor(
      of: find.byKey(const Key('skill-name-field')),
      matching: find.byType(Row),
    );
    expect(
      find.descendant(
        of: inputRow,
        matching: find.byKey(const Key('skill-type-field')),
      ),
      findsOneWidget,
    );

    expect(find.text('-- Choisir un framework --'), findsOneWidget);

    await tester.tap(find.byKey(const Key('skill-name-field')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Flutter').last,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skill-add')));
    await tester.pumpAndSettle();

    expect(addedSkillBody, {'name': 'Flutter', 'type': 'FRAMEWORK'});
    expect(find.text('Flutter · Framework'), findsOneWidget);

    // L'option déjà ajoutée ne réapparaît plus dans la liste des frameworks.
    await tester.tap(find.byKey(const Key('skill-name-field')));
    await tester.pumpAndSettle();
    expect(find.text('Flutter', skipOffstage: false), findsNothing);
    // Fermeture du menu avant de changer de type.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Le passage à Bibliothèque affiche la liste déroulante des bibliothèques.
    await tester.tap(find.byKey(const Key('skill-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bibliothèque').last);
    await tester.pumpAndSettle();
    expect(find.text('-- Choisir une bibliothèque --'), findsOneWidget);

    await tester.tap(find.byKey(const Key('skill-name-field')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Redux').last,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Redux').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('skill-add')));
    await tester.pumpAndSettle();

    expect(addedSkillBody, {'name': 'Redux', 'type': 'BIBLIOTHEQUE'});
    expect(find.text('Redux · Bibliothèque'), findsOneWidget);

    // Le passage à Compétence revient au champ texte libre.
    await tester.tap(find.byKey(const Key('skill-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Compétence').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('skill-name-field')),
      'CI/CD',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('skill-add')));
    await tester.pumpAndSettle();

    expect(addedSkillBody, {'name': 'CI/CD', 'type': 'COMPETENCE'});
    expect(find.text('CI/CD · Compétence'), findsOneWidget);
  });

  testWidgets('modifie le profil prérempli et actualise la page profil',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var title = 'Développeuse mobile';
    const githubUrl = 'https://github.com/dev';
    const linkedinUrl = 'https://www.linkedin.com/in/dev';
    const experienceYears = 4;
    Map<String, dynamic>? profileUpdateBody;
    final deps = buildDeps((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/developers/me':
          return jsonResponse({
            'id': 4,
            'profileId': 8,
            'prenom': 'Ada',
            'nom': 'Lovelace',
            'email': 'ada@example.com',
          }, 200);
        case 'GET /api/profiles/8':
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': title,
            'city': 'Tunis',
            'githubUrl': githubUrl,
            'linkedinUrl': linkedinUrl,
            'experienceYears': experienceYears,
            'hasCv': true,
          }, 200);
        case 'PUT /api/profiles/8':
          profileUpdateBody = jsonDecode(request.body) as Map<String, dynamic>;
          title = profileUpdateBody!['title'] as String;
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': title,
            'city': 'Tunis',
            'githubUrl': githubUrl,
            'linkedinUrl': linkedinUrl,
            'experienceYears': experienceYears,
            'hasCv': true,
          }, 200);
        case 'GET /api/profiles/8/languages':
          return jsonResponse({
            'languages': ['Dart']
          }, 200);
        case 'GET /api/profiles/8/skills':
          return jsonResponse([
            {'id': 3, 'name': 'Flutter', 'type': 'FRAMEWORK'}
          ], 200);
        case 'GET /api/profiles/8/bio':
          return jsonResponse({'bio': 'Développeuse mobile.'}, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());
    await tester
        .pumpWidget(MaterialApp(home: DeveloperProfileScreen(deps: deps)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-edit')));
    await tester.pumpAndSettle();

    final titleField = find.descendant(
      of: find.byKey(const Key('profile-title-field')),
      matching: find.byType(TextFormField),
    );
    expect(tester.widget<TextFormField>(titleField).controller!.text,
        'Développeuse mobile');
    await tester.enterText(titleField, 'Développeuse Flutter');
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();

    expect(find.text('Développeuse Flutter'), findsNWidgets(2));
    expect(find.text('Profil mis à jour.'), findsOneWidget);
    expect(profileUpdateBody, {
      'title': 'Développeuse Flutter',
      'city': 'Tunis',
      'githubUrl': githubUrl,
      'linkedinUrl': linkedinUrl,
      'experienceYears': experienceYears,
    });
  });

  testWidgets('modifie les informations personnelles depuis le profil',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var prenom = 'Ada';
    final deps = buildDeps((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/developers/me':
          return jsonResponse({
            'id': 4,
            'profileId': 8,
            'prenom': prenom,
            'nom': 'Lovelace',
            'email': 'ada@example.com',
          }, 200);
        case 'PUT /api/developers/me':
          prenom = (jsonDecode(request.body) as Map<String, dynamic>)['prenom']
              as String;
          return jsonResponse({
            'id': 4,
            'profileId': 8,
            'prenom': prenom,
            'nom': 'Lovelace',
            'email': 'ada@example.com',
          }, 200);
        case 'GET /api/profiles/8':
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': 'Ingénieure logiciel',
            'city': 'Tunis',
            'hasCv': false,
          }, 200);
        case 'GET /api/profiles/8/languages':
          return jsonResponse({'languages': []}, 200);
        case 'GET /api/profiles/8/skills':
        case 'GET /api/profiles/8/bio':
          return jsonResponse(
              request.url.path.endsWith('/bio') ? {'bio': ''} : [], 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());
    await tester
        .pumpWidget(MaterialApp(home: DeveloperProfileScreen(deps: deps)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-personal-edit')));
    await tester.pumpAndSettle();
    final firstName = find.descendant(
      of: find.byKey(const Key('profile-first-name-field')),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(firstName, 'Augusta');
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-personal-save')));
    await tester.pumpAndSettle();

    expect(prenom, 'Augusta');
    expect(
        find.text('Informations personnelles mises à jour.'), findsOneWidget);
    expect(find.text('Augusta'), findsOneWidget);
  });

  testWidgets('modifie les liens carrière sans effacer les autres champs',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Map<String, dynamic>? profileUpdateBody;
    final deps = buildDeps((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/developers/me':
          return jsonResponse({
            'id': 4,
            'profileId': 8,
            'prenom': 'Ada',
            'nom': 'Lovelace',
            'email': 'ada@example.com',
          }, 200);
        case 'GET /api/profiles/8':
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': 'Ingénieure logiciel',
            'city': 'Tunis',
            'githubUrl': 'https://github.com/ada',
            'linkedinUrl': 'https://www.linkedin.com/in/ada',
            'experienceYears': 7,
            'hasCv': true,
          }, 200);
        case 'GET /api/profiles/8/languages':
          return jsonResponse({
            'languages': ['Dart']
          }, 200);
        case 'GET /api/profiles/8/skills':
          return jsonResponse([], 200);
        case 'GET /api/profiles/8/bio':
          return jsonResponse({'bio': 'Développeuse.'}, 200);
        case 'PUT /api/profiles/8':
          profileUpdateBody = jsonDecode(request.body) as Map<String, dynamic>;
          return jsonResponse({
            'id': 8,
            'userId': 4,
            ...profileUpdateBody!,
            'hasCv': true,
          }, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ProfileCareerScreen(
              profile: const DeveloperProfile(
                id: 8,
                userId: 4,
                title: 'Ingénieure logiciel',
                city: 'Tunis',
                githubUrl: 'https://github.com/ada',
                linkedinUrl: 'https://www.linkedin.com/in/ada',
                experienceYears: 7,
                hasCv: true,
              ),
              service: deps.profileService,
              onProfileUpdated: (_) {},
              embedded: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-career-edit')));
    await tester.pumpAndSettle();
    final github = find.descendant(
      of: find.byKey(const Key('profile-github-field')),
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(github);
    await tester.enterText(github, 'https://github.com/ada-dev');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('profile-career-save')));
    await tester.tap(find.byKey(const Key('profile-career-save')));
    await tester.pumpAndSettle();

    expect(profileUpdateBody, {
      'title': 'Ingénieure logiciel',
      'city': 'Tunis',
      'githubUrl': 'https://github.com/ada-dev',
      'linkedinUrl': 'https://www.linkedin.com/in/ada',
      'experienceYears': 7,
    });
    expect(find.text('Profil mis à jour.'), findsOneWidget);
  });

  testWidgets('garde le profil sans débordement à 320 pixels', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final deps = buildDeps((request) async {
      switch (request.url.path) {
        case '/api/developers/me':
          return jsonResponse({
            'id': 4,
            'profileId': 8,
            'prenom': 'Alexandria',
            'nom': 'Développeuse',
            'email': 'alexandria.developpeuse@example.com',
          }, 200);
        case '/api/profiles/8':
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': 'Ingénieure logiciel mobile et Web',
            'city': 'La Marsa, Grand Tunis',
            'githubUrl':
                'https://github.com/developpeuse-avec-un-nom-tres-long',
            'linkedinUrl':
                'https://www.linkedin.com/in/developpeuse-mobile-web-profile',
            'experienceYears': 12,
            'hasCv': true,
          }, 200);
        case '/api/profiles/8/languages':
          return jsonResponse({
            'languages': ['JavaScript', 'TypeScript']
          }, 200);
        case '/api/profiles/8/skills':
          return jsonResponse([
            {'id': 3, 'name': 'Flutter', 'type': 'FRAMEWORK'}
          ], 200);
        case '/api/profiles/8/bio':
          return jsonResponse({
            'bio':
                'Développeuse mobile et Web spécialisée dans les applications accessibles et responsives.'
          }, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());

    await tester
        .pumpWidget(MaterialApp(home: DeveloperProfileScreen(deps: deps)));
    await tester.pumpAndSettle();
    expect(find.text('Complétion du profil'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Liens et expérience'),
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Liens et expérience'), findsOneWidget);
  });

  testWidgets(
      'refuse les champs d’offre obligatoires et les compétences manquantes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final deps =
        buildDeps((request) async => throw StateError('aucun appel attendu'));
    await tester.pumpWidget(MaterialApp(home: OffreFormScreen(deps: deps)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('offer-save')));
    await tester.pumpAndSettle();
    expect(find.text('Le titre est obligatoire.'), findsOneWidget);
    expect(find.text('La description est obligatoire.'), findsOneWidget);
    expect(find.text('Le secteur d’activité est obligatoire.'), findsOneWidget);
    expect(find.text('La ville est obligatoire.'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('offer-title-field')),
        matching: find.byType(TextFormField),
      ),
      'Développeur Flutter',
    );
    await tester.enterText(find.byKey(const Key('offer-description-field')),
        'Créer une application mobile.');
    await tester.tap(find.byKey(const Key('offer-sector-field')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Développement logiciel').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-city-field')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ariana').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-save')));
    await tester.pumpAndSettle();
    expect(find.text('Indiquez au moins une compétence recherchée.'),
        findsOneWidget);
  });

  testWidgets(
      'publie une offre avec ses compétences et les affiche dans Mes offres',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final calls = <String>[];
    var offerCreated = false;
    Map<String, dynamic>? createBody;
    final deps = buildDeps((request) async {
      calls.add('${request.method} ${request.url.path}');
      if (request.method == 'GET') {
        return jsonResponse(
          offerCreated
              ? [
                  {
                    'id': 15,
                    'title': 'Développeur Flutter',
                    'description': 'Créer une application mobile.',
                    'skills': ['Flutter'],
                  }
                ]
              : [],
          200,
        );
      }
      if (request.method == 'POST') {
        offerCreated = true;
        createBody = jsonDecode(request.body) as Map<String, dynamic>;
        return jsonResponse({
          'id': 15,
          'title': 'Développeur Flutter',
          'description': 'Créer une application mobile.',
          'secteur': 'Développement logiciel',
          'ville': 'Ariana',
          'skills': ['Flutter'],
        }, 201);
      }
      return http.Response('', 204);
    });
    deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');
    await tester
        .pumpWidget(MaterialApp(home: OffresOrganisationScreen(deps: deps)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offers-empty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('offer-create')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('offer-title-field')),
        matching: find.byType(TextFormField),
      ),
      'Développeur Flutter',
    );
    await tester.enterText(find.byKey(const Key('offer-description-field')),
        'Créer une application mobile.');
    await tester.tap(find.byKey(const Key('offer-sector-field')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Développement logiciel').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-city-field')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ariana').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('offer-skill-field')), 'Reac');
    await tester.pumpAndSettle();
    expect(find.text('React'), findsOneWidget);
    await tester.tap(find.text('React'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-save')));
    await tester.pumpAndSettle();

    expect(find.text('Offre publiée avec succès.'), findsOneWidget);
    expect(find.text('Développeur Flutter'), findsOneWidget);
    expect(calls, contains('POST /api/organisation/offres'));
    expect(createBody, containsPair('secteur', 'Développement logiciel'));
    expect(createBody, containsPair('ville', 'Ariana'));
    expect(createBody, containsPair('skills', ['React']));
  });

  testWidgets('affiche toute la liste des compétences et permet de la défiler',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final deps =
        buildDeps((request) async => throw StateError('aucun appel attendu'));
    await tester.pumpWidget(MaterialApp(home: OffreFormScreen(deps: deps)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('offer-skill-field')));
    await tester.pumpAndSettle();

    expect(find.text('ABAP'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('React'),
      120,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('React'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('affiche le nom de l’organisation dans son espace et son profil',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final requests = <String>[];
    final deps = buildDeps((request) async {
      requests.add('${request.method} ${request.url.path}');
      if (request.method == 'GET' &&
          request.url.path == '/api/organisation/offres') {
        return jsonResponse([], 200);
      }
      if (request.method == 'GET' &&
          request.url.path == '/api/organisation/session') {
        return jsonResponse({
          'raisonSociale': 'DevOnDeck Studio',
          'secteur': 'Développement logiciel',
          'ville': 'Tunis',
          'email': 'contact@devondeck.tn',
          'siteWeb': null,
        }, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

    await tester.pumpWidget(
      MaterialApp(
        home: OffresOrganisationScreen(deps: deps),
      ),
    );
    await tester.pumpAndSettle();

    expect(requests, contains('GET /api/organisation/session'));
    expect(find.text('Impossible de charger le profil organisation.'),
        findsNothing);
    expect(find.byKey(const Key('organisation-profile-name')), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const Key('organisation-offers-name-heading')),
          )
          .data,
      'DevOnDeck Studio',
    );
    expect(
      find.byKey(const Key('organisation-profile-name')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('limite à cinq langages et enregistre la sélection',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    http.Request? updateRequest;
    final deps = buildDeps((request) async {
      if (request.method == 'PUT') updateRequest = request;
      if (request.url.path.endsWith('/languages')) {
        return jsonResponse({'languages': []}, 200);
      }
      return jsonResponse({'message': 'Erreur.'}, 400);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());
    final service = DeveloperProfileService(deps.api);
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileLanguagesScreen(profileId: 8, service: service),
      ),
    );
    await tester.pumpAndSettle();

    for (final language in [
      'ABAP',
      'TypeScript',
      'Python',
      'Java',
      'C#',
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(DropdownField),
          matching: find.byType(TextFormField),
        ),
      );
      await tester.pumpAndSettle();
      final languageOption = find.text(language);
      await tester.dragUntilVisible(
        languageOption,
        find.byType(ListView).last,
        const Offset(0, -500),
      );
      await tester.tap(languageOption);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile-language-add')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Maximum 5 langages atteint.'), findsOneWidget);
    expect(find.textContaining('5/5'), findsOneWidget);
    final languageField = find.descendant(
      of: find.byType(DropdownField),
      matching: find.byType(TextFormField),
    );
    expect(tester.widget<TextFormField>(languageField).enabled, isFalse);

    await tester.tap(find.byKey(const Key('languages-save')));
    await tester.pumpAndSettle();
    expect(updateRequest, isNotNull);
    expect(
        (jsonDecode(updateRequest!.body) as Map<String, dynamic>)['languages'],
        hasLength(5));
  });

  testWidgets('profile language controls fit with the app theme on phones',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final deps = buildDeps((request) async {
      if (request.url.path.endsWith('/languages')) {
        return jsonResponse({'languages': []}, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: ProfileLanguagesScreen(
          profileId: 8,
          service: DeveloperProfileService(deps.api),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('modifie une offre et exige une confirmation avant suppression',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var offerTitle = 'Développeur Flutter';
    var hasOffer = true;
    final calls = <String>[];
    final deps = buildDeps((request) async {
      final path = '${request.method} ${request.url.path}';
      calls.add(path);
      if (request.method == 'GET') {
        return jsonResponse(
          hasOffer
              ? [
                  {
                    'id': 15,
                    'title': offerTitle,
                    'description': 'Créer une application mobile.',
                    'secteur': 'Tech',
                    'ville': 'Tunis',
                    'skills': ['Flutter'],
                  }
                ]
              : [],
          200,
        );
      }
      if (request.method == 'PUT') {
        offerTitle = (jsonDecode(request.body) as Map<String, dynamic>)['title']
            as String;
        return jsonResponse({
          'id': 15,
          'title': offerTitle,
          'description': 'Créer une application mobile.',
          'skills': ['Flutter'],
        }, 200);
      }
      if (request.method == 'DELETE') {
        hasOffer = false;
        return http.Response('', 204);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');
    await tester
        .pumpWidget(MaterialApp(home: OffresOrganisationScreen(deps: deps)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('offer-edit-15')));
    await tester.pumpAndSettle();
    final titleField = find.descendant(
      of: find.byKey(const Key('offer-title-field')),
      matching: find.byType(TextFormField),
    );
    expect(
        tester.widget<TextFormField>(titleField).controller!.text, offerTitle);
    await tester.enterText(titleField, 'Ingénieure Flutter');
    await tester.tap(find.byKey(const Key('offer-save')));
    await tester.pumpAndSettle();
    expect(calls, contains('PUT /api/organisation/offres/15'));
    expect(find.text('Ingénieure Flutter'), findsOneWidget);

    await tester.tap(find.byKey(const Key('offer-delete-15')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-delete-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('Ingénieure Flutter'), findsOneWidget);
    expect(calls, isNot(contains('DELETE /api/organisation/offres/15')));

    await tester.tap(find.byKey(const Key('offer-delete-15')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-delete-confirm')));
    await tester.pumpAndSettle();
    expect(calls, contains('DELETE /api/organisation/offres/15'));
    expect(find.byKey(const Key('offers-empty')), findsOneWidget);
  });
}
