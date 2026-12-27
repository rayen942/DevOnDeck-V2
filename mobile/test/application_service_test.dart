import 'package:devondeck_mobile/applications/application_service.dart';
import 'package:devondeck_mobile/core/api_client.dart';
import 'package:devondeck_mobile/screens/developer_applications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  group('service candidatures développeur (US-38)', () {
    test('appelle GET /api/developer/applications et parse la liste', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse([
          {
            'id': 1,
            'jobOfferId': 10,
            'organisation': 'Acme Corp',
            'offer': 'Développeur Flutter',
            'appliedAt': '2026-12-20T09:30:00',
            'status': 'PENDING',
          },
        ], 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      final list = await ApplicationService(deps.api).listApplications();

      expect(captured.method, 'GET');
      expect(captured.url.path, '/api/developer/applications');
      expect(list.single.organisation, 'Acme Corp');
      expect(list.single.offer, 'Développeur Flutter');
      expect(list.single.statusLabel, 'En attente');
    });

    test('lève ApiException si la réponse n’est pas une liste', () async {
      final deps =
          buildDeps((request) async => jsonResponse({'bad': true}, 200));
      deps.api.token = fakeJwt(expiry: inOneHour());

      expect(
        () => ApplicationService(deps.api).listApplications(),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('écran candidatures développeur (US-38)', () {
    testWidgets('affiche liste vide', (tester) async {
      final deps = buildDeps((request) async => jsonResponse([], 200));
      deps.api.token = fakeJwt(expiry: inOneHour());

      await tester.pumpWidget(
          MaterialApp(home: DeveloperApplicationsScreen(deps: deps)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('applications-empty')), findsOneWidget);
    });

    testWidgets('affiche liste remplie avec statuts et erreur avec réessayer',
        (tester) async {
      var fail = true;
      final deps = buildDeps((request) async {
        if (fail) {
          return jsonResponse({'message': 'Erreur réseau.'}, 500);
        }
        return jsonResponse([
          {
            'id': 1,
            'jobOfferId': 10,
            'organisation': 'Acme Corp',
            'offer': 'Développeur Flutter',
            'appliedAt': '2026-12-20T09:30:00',
            'status': 'PENDING',
          },
          {
            'id': 2,
            'jobOfferId': 11,
            'organisation': 'Beta Tech',
            'offer': 'Ingénieur Mobile',
            'appliedAt': '2026-12-18T14:00:00',
            'status': 'ACCEPTED',
          },
        ], 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      await tester.pumpWidget(
          MaterialApp(home: DeveloperApplicationsScreen(deps: deps)));
      await tester.pumpAndSettle();
      expect(find.text('Erreur réseau.'), findsOneWidget);

      fail = false;
      await tester.tap(find.byKey(const Key('applications-retry')));
      await tester.pumpAndSettle();

      expect(find.text('Développeur Flutter'), findsOneWidget);
      expect(find.text('Acme Corp'), findsOneWidget);
      expect(find.text('En attente'), findsOneWidget);
      expect(find.text('Ingénieur Mobile'), findsOneWidget);
      expect(find.text('Acceptée'), findsOneWidget);
      expect(find.textContaining('20 déc. 2026 à 09:30'), findsOneWidget);
    });
  });
}
