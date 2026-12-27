import 'package:devondeck_mobile/dashboard/dashboard_service.dart';
import 'package:devondeck_mobile/messages/message_service.dart';
import 'package:devondeck_mobile/screens/home_screens.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  group('espace personnel développeur (US-39)', () {
    testWidgets('ouvre les offres depuis la navigation et permet de postuler',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var applied = false;
      Map<String, dynamic>? applicationBody;
      final deps = buildDeps((request) async {
        switch ('${request.method} ${request.url.path}') {
          case 'GET /api/auth/me':
            return jsonResponse(
                {'email': 'ada@example.com', 'role': 'DEVELOPPEUR'}, 200);
          case 'GET /api/developer/dashboard':
            return jsonResponse(
                {'profileCompletionPercentage': 80, 'unreadMessages': 2}, 200);
          case 'GET /api/developer/offers':
            return jsonResponse([
              {
                'id': 10,
                'title': 'Développeuse Flutter',
                'organisation': 'Acme',
                'ville': 'Tunis',
                'secteur': 'Technologie',
                'description': 'Créer une application mobile.',
                'skills': ['Flutter', 'Dart'],
                'createdAt': '2026-12-22T10:15:00',
              },
            ], 200);
          case 'GET /api/developer/applications':
            return jsonResponse(
              applied
                  ? [
                      {
                        'id': 3,
                        'jobOfferId': 10,
                        'organisation': 'Acme',
                        'offer': 'Développeuse Flutter',
                        'appliedAt': '2026-12-24T10:15:00',
                        'status': 'PENDING',
                      },
                    ]
                  : [],
              200,
            );
          case 'POST /api/developer/applications':
            applicationBody = jsonDecode(request.body) as Map<String, dynamic>;
            applied = true;
            return jsonResponse({}, 201);
        }
        return jsonResponse({'message': 'Introuvable.'}, 404);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      await tester
          .pumpWidget(MaterialApp(home: DeveloperHomeScreen(deps: deps)));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav-dev-offers')));
      await tester.pumpAndSettle();
      expect(find.text('Offres d’emploi'), findsOneWidget);
      expect(find.text('Développeuse Flutter'), findsOneWidget);
      expect(find.text('Acme · Tunis'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);

      await tester.tap(find.byKey(const Key('developer-offer-apply-10')));
      await tester.pumpAndSettle();
      expect(applicationBody, {'jobOfferId': 10});
      expect(find.text('Déjà candidaté'), findsOneWidget);
      expect(find.textContaining('Votre candidature pour'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav-dev-home')));
      await tester.pumpAndSettle();
      final offersShortcut = find.text('Parcourir les offres');
      await tester.ensureVisible(offersShortcut);
      await tester.tap(offersShortcut);
      await tester.pumpAndSettle();
      expect(find.text('Offres d’emploi'), findsOneWidget);
    });

    test('parse GET /api/developer/dashboard et GET /api/messages/received',
        () async {
      final deps = buildDeps((request) async {
        if (request.url.path == '/api/developer/dashboard') {
          return jsonResponse({
            'profileCompletionPercentage': 70,
            'unreadMessages': 3,
          }, 200);
        }
        return jsonResponse([
          {
            'id': 5,
            'senderOrganisationId': 2,
            'senderOrganisationName': 'Acme',
            'content': 'Bonjour !',
            'sentAt': '2026-12-22T10:15:00',
            'read': false,
          },
        ], 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      final stats = await DashboardService(deps.api).getDeveloperDashboard();
      final messages = await MessageService(deps.api).listReceivedMessages();

      expect(stats.profileCompletionPercentage, 70);
      expect(stats.unreadMessages, 3);
      expect(messages.single.senderOrganisationName, 'Acme');
      expect(messages.single.read, isFalse);
    });

    testWidgets(
        'affiche indicateurs et navigue entre les onglets de la barre inférieure',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var notificationRead = false;
      final deps = buildDeps((request) async {
        switch (request.url.path) {
          case '/api/auth/me':
            return jsonResponse(
                {'email': 'ada@example.com', 'role': 'DEVELOPPEUR'}, 200);
          case '/api/developer/dashboard':
            return jsonResponse(
                {'profileCompletionPercentage': 80, 'unreadMessages': 2}, 200);
          case '/api/developer/applications':
            return jsonResponse([
              {
                'id': 1,
                'jobOfferId': 10,
                'organisation': 'Acme',
                'offer': 'Dev Flutter',
                'appliedAt': '2026-12-20T09:00:00',
                'status': 'PENDING',
              },
            ], 200);
          case '/api/messages/received':
            return jsonResponse([
              {
                'id': 5,
                'senderOrganisationId': 2,
                'senderOrganisationName': 'Acme',
                'content': 'Intéressés par votre profil.',
                'sentAt': '2026-12-22T10:15:00',
                'read': false,
              },
            ], 200);
          case '/api/notifications':
            return jsonResponse([
              {
                'id': 6,
                'message': 'Nouvelle notification',
                'read': notificationRead,
                'createdAt': '2026-12-22T10:15:00',
              },
            ], 200);
          case '/api/notifications/6/read':
            notificationRead = true;
            return jsonResponse({
              'id': 6,
              'message': 'Nouvelle notification',
              'read': true,
              'createdAt': '2026-12-22T10:15:00',
            }, 200);
          case '/api/developers/me':
            return jsonResponse({
              'id': 1,
              'profileId': 8,
              'prenom': 'Ada',
              'nom': 'Lovelace',
              'email': 'ada@example.com',
            }, 200);
          case '/api/profiles/8':
            return jsonResponse(
                {'id': 8, 'userId': 1, 'title': 'Dev Flutter', 'city': 'Tunis'},
                200);
        }
        return jsonResponse({'message': 'Introuvable.'}, 404);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      await tester
          .pumpWidget(MaterialApp(home: DeveloperHomeScreen(deps: deps)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: 'developer dashboard layout');

      expect(find.text('Ada Lovelace'), findsOneWidget);
      expect(find.byKey(const Key('developer-home-name')), findsOneWidget);
      expect(find.text('Complétion du profil'), findsOneWidget);
      expect(find.text('80 %'), findsOneWidget);
      expect(find.text('Messages non lus'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('developer-bottom-nav')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('nav-dev-applications')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'applications layout');
      expect(find.text('Suivi de mes candidatures'), findsOneWidget);
      expect(find.text('Dev Flutter'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav-dev-messages')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'messages layout');
      expect(find.text('Intéressés par votre profil.'), findsOneWidget);
      expect(find.text('Marquer comme lue'), findsOneWidget);
      await tester.tap(find.text('Marquer comme lue'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('developer-bottom-nav')),
          matching: find.text('1'),
        ),
        findsNothing,
      );

      await tester.tap(find.byKey(const Key('nav-dev-profile')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull,
          reason: 'developer profile layout');
      expect(find.text('Mon profil développeur'), findsOneWidget);
      expect(find.text('Dev Flutter'), findsNWidgets(2));
    });
  });
}
