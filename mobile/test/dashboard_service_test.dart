import 'package:devondeck_mobile/core/api_client.dart';
import 'package:devondeck_mobile/dashboard/dashboard_service.dart';
import 'package:devondeck_mobile/screens/organisation_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  group('service tableau de bord organisation (US-40)', () {
    test('appelle GET /api/organization/dashboard et parse les statistiques',
        () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({
          'publishedOffers': 4,
          'messagesSent': 12,
          'candidatesContacted': 6,
        }, 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      final stats = await DashboardService(deps.api).getOrganizationDashboard();

      expect(captured.method, 'GET');
      expect(captured.url.path, '/api/organization/dashboard');
      expect(stats.publishedOffers, 4);
      expect(stats.messagesSent, 12);
      expect(stats.candidatesContacted, 6);
    });

    test('lève ApiException si la réponse est incomplète', () async {
      final deps = buildDeps(
          (request) async => jsonResponse({'publishedOffers': 1}, 200));
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      expect(
        () => DashboardService(deps.api).getOrganizationDashboard(),
        throwsA(isA<ApiException>()),
      );
    });
  });

  group('écran tableau de bord organisation (US-40)', () {
    testWidgets('affiche les cartes statistiques et les raccourcis',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final deps = buildDeps((request) async {
        return jsonResponse({
          'publishedOffers': 3,
          'messagesSent': 8,
          'candidatesContacted': 5,
        }, 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(
          MaterialApp(home: OrganisationDashboardScreen(deps: deps)));
      await tester.pumpAndSettle();

      expect(find.text('Offres publiées'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Candidats contactés'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('Messages envoyés'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.byKey(const Key('dashboard-publish-offer')), findsOneWidget);
      expect(
          find.byKey(const Key('dashboard-search-developers')), findsOneWidget);
      expect(find.byKey(const Key('dashboard-organisation-profile')),
          findsNothing);
    });

    testWidgets('affiche erreur puis permet de réessayer', (tester) async {
      var fail = true;
      final deps = buildDeps((request) async {
        if (fail) {
          return jsonResponse({'message': 'Indisponible.'}, 500);
        }
        return jsonResponse({
          'publishedOffers': 0,
          'messagesSent': 0,
          'candidatesContacted': 0,
        }, 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(
          MaterialApp(home: OrganisationDashboardScreen(deps: deps)));
      await tester.pumpAndSettle();
      expect(find.text('Indisponible.'), findsOneWidget);

      fail = false;
      await tester.tap(find.byKey(const Key('org-dashboard-retry')));
      await tester.pumpAndSettle();
      expect(find.text('Offres publiées'), findsOneWidget);
    });
  });
}
