import 'dart:convert';

import 'package:devondeck_mobile/profile/developer_profile_service.dart';
import 'package:devondeck_mobile/screens/developer_profile_screen.dart';
import 'package:devondeck_mobile/screens/offres_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  testWidgets('modifie le profil prérempli et actualise la page profil',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var title = 'Développeuse mobile';
    final deps = buildDeps((request) async {
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/developers/me':
          return jsonResponse({'id': 4, 'profileId': 8}, 200);
        case 'GET /api/profiles/8':
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': title,
            'city': 'Tunis',
          }, 200);
        case 'PUT /api/profiles/8':
          title = (jsonDecode(request.body) as Map<String, dynamic>)['title']
              as String;
          return jsonResponse({
            'id': 8,
            'userId': 4,
            'title': title,
            'city': 'Tunis',
          }, 200);
      }
      return jsonResponse({'message': 'Introuvable.'}, 404);
    });
    deps.api.token = fakeJwt(expiry: inOneHour());
    await tester
        .pumpWidget(MaterialApp(home: DeveloperProfileScreen(deps: deps)));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-edit')));
    await tester.pumpAndSettle();
    expect(find.text('Modifier mon profil'), findsOneWidget);

    final titleField = find.descendant(
      of: find.byKey(const Key('profile-title-field')),
      matching: find.byType(TextFormField),
    );
    expect(tester.widget<TextFormField>(titleField).controller!.text,
        'Développeuse mobile');
    await tester.enterText(titleField, 'Développeuse Flutter');
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();

    expect(find.text('Développeuse Flutter'), findsOneWidget);
    expect(find.text('Profil modifié avec succès.'), findsOneWidget);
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

    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('offer-title-field')),
        matching: find.byType(TextFormField),
      ),
      'Développeur Flutter',
    );
    await tester.enterText(find.byKey(const Key('offer-description-field')),
        'Créer une application mobile.');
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
        return jsonResponse({
          'id': 15,
          'title': 'Développeur Flutter',
          'description': 'Créer une application mobile.',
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
    await tester.enterText(
        find.byKey(const Key('offer-skill-field')), 'Flutter');
    await tester.tap(find.byKey(const Key('offer-skill-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-save')));
    await tester.pumpAndSettle();

    expect(find.text('Offre publiée avec succès.'), findsOneWidget);
    expect(find.text('Développeur Flutter'), findsOneWidget);
    expect(calls, contains('POST /api/organisation/offres'));
  });

  testWidgets('le sixième langage est refusé et la sélection est enregistrée',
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
      'JavaScript',
      'TypeScript',
      'Python',
      'Java',
      'C#'
    ]) {
      await tester.tap(find.widgetWithText(FilterChip, language));
      await tester.pump();
    }
    await tester.tap(find.widgetWithText(FilterChip, 'C++'));
    await tester.pumpAndSettle();
    expect(find.text('Vous ne pouvez pas ajouter plus de 5 langages.'),
        findsOneWidget);
    expect(find.textContaining('5/5'), findsOneWidget);

    await tester.tap(find.byKey(const Key('languages-save')));
    await tester.pumpAndSettle();
    expect(updateRequest, isNotNull);
    expect(
        (jsonDecode(updateRequest!.body) as Map<String, dynamic>)['languages'],
        hasLength(5));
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
