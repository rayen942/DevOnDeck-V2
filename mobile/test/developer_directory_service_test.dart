import 'package:devondeck_mobile/core/api_client.dart';
import 'package:devondeck_mobile/developers/developer_directory_service.dart';
import 'package:devondeck_mobile/screens/developers_screen.dart';
import 'package:devondeck_mobile/widgets/match_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

Map<String, dynamic> _devJson(
  int id, {
  String prenom = 'Ada',
  String nom = 'Lovelace',
  int? matchPercent,
}) {
  return {
    'developerId': id,
    'profileId': id + 100,
    'prenom': prenom,
    'nom': nom,
    'title': 'Développeur Flutter',
    'city': 'Tunis',
    'experienceYears': 3,
    'languages': ['Dart', 'Java'],
    'matchPercent': matchPercent,
  };
}

Map<String, dynamic> _pageJson(
  List<Map<String, dynamic>> content, {
  int page = 0,
  int size = 10,
  int? totalElements,
  int? totalPages,
  bool first = true,
  bool last = true,
}) {
  return {
    'content': content,
    'page': page,
    'size': size,
    'totalElements': totalElements ?? content.length,
    'totalPages': totalPages ?? (content.isEmpty ? 0 : 1),
    'first': first,
    'last': last,
  };
}

void main() {
  group('service liste des développeurs (US-34 & US-35)', () {
    test('appelle GET /api/developers avec pagination et parse la réponse',
        () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse(
          _pageJson([_devJson(1)],
              page: 1, totalElements: 11, totalPages: 2, first: false),
          200,
        );
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      final page = await DeveloperDirectoryService(deps.api)
          .listDevelopers(page: 1, size: 10);

      expect(captured.method, 'GET');
      expect(captured.url.path, '/api/developers');
      expect(captured.url.queryParameters, {'page': '1', 'size': '10'});
      expect(captured.headers['authorization'], startsWith('Bearer '));
      expect(page.content, hasLength(1));
      expect(page.content.single.fullName, 'Ada Lovelace');
      expect(page.content.single.languages, ['Dart', 'Java']);
      expect(page.last, isTrue);
    });

    test('transmet q, languages et frameworks en query params', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse(_pageJson([]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await DeveloperDirectoryService(deps.api).listDevelopers(
        q: '  Java  ',
        languages: ['Java', 'Dart'],
        frameworks: ['Spring Boot'],
        page: 0,
        size: 10,
      );

      expect(captured.url.queryParametersAll, {
        'page': ['0'],
        'size': ['10'],
        'q': ['Java'],
        'languages': ['Java', 'Dart'],
        'frameworks': ['Spring Boot'],
      });
    });

    test('lève une ApiException si la réponse est invalide', () async {
      final deps =
          buildDeps((request) async => jsonResponse({'bad': true}, 200));
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      expect(
        () => DeveloperDirectoryService(deps.api).listDevelopers(),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('écran liste des développeurs (US-34)', () {
    testWidgets('affiche état vide', (tester) async {
      final deps =
          buildDeps((request) async => jsonResponse(_pageJson([]), 200));
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('developers-empty')), findsOneWidget);
    });

    testWidgets('guide vers les offres si aucune offre à comparer',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/organisation/offres') {
          return jsonResponse([], 200);
        }
        return jsonResponse(_pageJson([]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();

      expect(find.text('Vous n’avez encore aucune offre publiée.'),
          findsOneWidget);
      await tester.tap(find.byKey(const Key('developers-offer-select')));
      await tester.pumpAndSettle();
      expect(
          find.byKey(const Key('developers-no-offers-option')), findsOneWidget);
      await tester.tap(find.text('Aucune').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('developers-publish-offer')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('offers-empty')), findsOneWidget);
    });

    testWidgets('affiche erreur puis permet de réessayer', (tester) async {
      var fail = true;
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/organisation/offres') {
          return jsonResponse([], 200);
        }
        if (fail) {
          return jsonResponse({'message': 'Erreur serveur.'}, 500);
        }
        return jsonResponse(
            _pageJson([_devJson(1, prenom: 'Grace', nom: 'Hopper')]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();
      expect(find.text('Erreur serveur.'), findsOneWidget);

      fail = false;
      await tester.tap(find.byKey(const Key('developers-retry')));
      await tester.pumpAndSettle();
      expect(find.text('Grace Hopper'), findsOneWidget);
      expect(find.text('Développeur Flutter'), findsOneWidget);
      expect(find.text('Dart'), findsOneWidget);
    });

    testWidgets('charge la page suivante au défilement', (tester) async {
      final requestedPages = <String?>[];
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/organisation/offres') {
          return jsonResponse([], 200);
        }
        final page = request.url.queryParameters['page'];
        requestedPages.add(page);
        if (page == '0') {
          return jsonResponse(
            _pageJson(
              List.generate(
                  10, (i) => _devJson(i + 1, prenom: 'Dev', nom: '${i + 1}')),
              totalElements: 12,
              totalPages: 2,
              last: false,
            ),
            200,
          );
        }
        return jsonResponse(
          _pageJson([_devJson(11, prenom: 'Dev', nom: '11')],
              page: 1, totalElements: 12, totalPages: 2, first: false),
          200,
        );
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();
      expect(requestedPages, ['0']);

      await tester.drag(
          find.byKey(const Key('developers-list')), const Offset(0, -2500));
      await tester.pumpAndSettle();

      expect(requestedPages, ['0', '1']);
      expect(find.text('Dev 11'), findsOneWidget);
    });
  });

  group('recherche et filtres (US-35)', () {
    testWidgets('recherche seule avec debounce et reset à la page 0',
        (tester) async {
      final requests = <Map<String, List<String>>>[];
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/organisation/offres') {
          return jsonResponse([], 200);
        }
        requests.add(request.url.queryParametersAll);
        return jsonResponse(
            _pageJson([_devJson(1, prenom: 'Linus', nom: 'Torvalds')]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();
      requests.clear();

      await tester.enterText(
          find.byKey(const Key('developers-search')), 'Java');
      await tester.pump(const Duration(milliseconds: 200));
      expect(requests, isEmpty);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(requests.single['q'], ['Java']);
      expect(requests.single['page'], ['0']);
    });

    testWidgets(
        'filtres seuls, combinés avec recherche, aucun résultat et réinitialisation',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final requests = <Map<String, List<String>>>[];
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/organisation/offres') {
          return jsonResponse([], 200);
        }
        final params = request.url.queryParametersAll;
        requests.add(params);
        final hasCombo = params['q']?.contains('Senior') == true &&
            params['languages']?.contains('Dart') == true &&
            params['frameworks']?.contains('Flutter') == true;
        if (hasCombo) {
          return jsonResponse(_pageJson([]), 200);
        }
        return jsonResponse(_pageJson([_devJson(1)]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();
      requests.clear();

      // Filtres seuls (langage + framework)
      await tester.tap(find.byKey(const Key('developers-filters-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Dart'));
      await tester.ensureVisible(find.widgetWithText(FilterChip, 'Flutter'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Flutter'));
      await tester.tap(find.byKey(const Key('filters-sheet-apply')));
      await tester.pumpAndSettle();

      expect(requests.last['languages'], ['Dart']);
      expect(requests.last['frameworks'], ['Flutter']);
      expect(requests.last['q'], isNull);
      expect(requests.last['page'], ['0']);

      // Combinaison recherche + filtres -> aucun résultat
      await tester.enterText(
          find.byKey(const Key('developers-search')), 'Senior');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(requests.last['q'], ['Senior']);
      expect(requests.last['languages'], ['Dart']);
      expect(requests.last['frameworks'], ['Flutter']);
      expect(find.byKey(const Key('developers-no-results')), findsOneWidget);

      // Réinitialisation complète
      await tester.tap(find.byKey(const Key('developers-empty-reset')));
      await tester.pumpAndSettle();

      expect(requests.last['q'], isNull);
      expect(requests.last['languages'], isNull);
      expect(requests.last['frameworks'], isNull);
      expect(requests.last['page'], ['0']);
      expect(find.text('Ada Lovelace'), findsOneWidget);
    });
  });

  group('pourcentage de correspondance (US-36)', () {
    test('transmet offerId et sort=match à GET /api/developers', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse(_pageJson([_devJson(1, matchPercent: 75)]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      final page =
          await DeveloperDirectoryService(deps.api).listDevelopers(offerId: 42);

      expect(captured.url.queryParameters, {
        'page': '0',
        'size': '10',
        'offerId': '42',
        'sort': 'match',
      });
      expect(page.content.single.matchPercent, 75);
    });

    testWidgets(
        'sélectionne une offre, affiche les badges 100%, 50%, 0% dans l’ordre serveur',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final developerRequests = <Map<String, String>>[];
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/organisation/offres') {
          return jsonResponse([
            {
              'id': 7,
              'title': 'Dev Mobile Senior',
              'description': 'Flutter',
              'skills': ['Dart', 'Flutter'],
            },
            {
              'id': 8,
              'title': 'Offre sans compétence',
              'description': 'Ouverte',
              'skills': [],
            },
          ], 200);
        }
        developerRequests.add(request.url.queryParameters);
        final offerId = request.url.queryParameters['offerId'];
        if (offerId == '7') {
          return jsonResponse(
            _pageJson([
              _devJson(1, prenom: 'Amina', nom: 'Top', matchPercent: 100),
              _devJson(2, prenom: 'Sami', nom: 'Mid', matchPercent: 50),
              _devJson(3, prenom: 'Nour', nom: 'Low', matchPercent: 0),
            ]),
            200,
          );
        }
        if (offerId == '8') {
          return jsonResponse(
            _pageJson(
                [_devJson(1, prenom: 'Amina', nom: 'Top', matchPercent: 0)]),
            200,
          );
        }
        return jsonResponse(
            _pageJson([_devJson(1, prenom: 'Amina', nom: 'Top')]), 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(MaterialApp(home: DevelopersScreen(deps: deps)));
      await tester.pumpAndSettle();

      // Aucune offre sélectionnée -> aucun badge
      expect(find.byType(MatchBadge), findsNothing);

      // Sélection offre 7
      await tester.tap(find.byKey(const Key('developers-offer-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dev Mobile Senior').last);
      await tester.pumpAndSettle();

      expect(developerRequests.last['offerId'], '7');
      expect(developerRequests.last['sort'], 'match');
      expect(developerRequests.last['page'], '0');

      await tester.tap(find.byKey(const Key('developers-sort-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pertinence').last);
      await tester.pumpAndSettle();
      expect(developerRequests.last['sort'], 'default');

      await tester.tap(find.byKey(const Key('developers-sort-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Meilleure correspondance').last);
      await tester.pumpAndSettle();
      expect(developerRequests.last['sort'], 'match');

      expect(find.text('Correspondance : 100 %'), findsOneWidget);
      expect(find.text('Correspondance : 50 %'), findsOneWidget);
      expect(find.text('Correspondance : 0 %'), findsOneWidget);

      final y100 = tester.getTopLeft(find.text('Correspondance : 100 %')).dy;
      final y50 = tester.getTopLeft(find.text('Correspondance : 50 %')).dy;
      final y0 = tester.getTopLeft(find.text('Correspondance : 0 %')).dy;
      expect(y100, lessThan(y50));
      expect(y50, lessThan(y0));

      // Sélection offre sans compétence -> 0 %
      await tester.tap(find.byKey(const Key('developers-offer-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Offre sans compétence').last);
      await tester.pumpAndSettle();

      expect(developerRequests.last['offerId'], '8');
      expect(find.text('Correspondance : 0 %'), findsOneWidget);
    });

    testWidgets('couleurs du badge selon les seuils web (75 / 50)',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                MatchBadge(key: Key('b-100'), percent: 100),
                MatchBadge(key: Key('b-50'), percent: 50),
                MatchBadge(key: Key('b-0'), percent: 0),
              ],
            ),
          ),
        ),
      );

      Color bgOf(String key) => (tester
              .widget<Container>(find.descendant(
                of: find.byKey(Key(key)),
                matching: find.byType(Container),
              ))
              .decoration as BoxDecoration)
          .color!;

      expect(bgOf('b-100'), const Color(0xFFECFDF5));
      expect(bgOf('b-50'), const Color(0xFFFFFBEB));
      expect(bgOf('b-0'), const Color(0xFFF3F4F6));
    });
  });
}
