import 'dart:async';
import 'dart:convert';

import 'package:devondeck_mobile/core/api_client.dart';
import 'package:devondeck_mobile/developers/developer_directory_service.dart';
import 'package:devondeck_mobile/messages/message_service.dart';
import 'package:devondeck_mobile/screens/send_message_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

const _developer = AvailableDeveloper(
  developerId: 7,
  profileId: 107,
  prenom: 'Ada',
  nom: 'Lovelace',
  title: 'Développeuse Flutter',
  languages: ['Dart'],
);

void main() {
  group('service envoi de message (US-37)', () {
    test('envoie POST /api/messages (201) avec le contenu nettoyé', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({
          'id': 9,
          'senderOrganisationId': 2,
          'recipientDeveloperId': 7,
          'content': 'Bonjour Ada',
          'sentAt': '2026-12-23T12:00:00',
          'read': false,
        }, 201);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      final sent = await MessageService(deps.api).sendMessage(
        recipientDeveloperId: 7,
        content: '  Bonjour Ada  ',
      );

      expect(captured.method, 'POST');
      expect(captured.url.path, '/api/messages');
      expect(jsonDecode(captured.body), {
        'recipientDeveloperId': 7,
        'content': 'Bonjour Ada',
      });
      expect(sent.id, 9);
      expect(sent.read, isFalse);
    });

    test('refuse un message vide sans appel réseau', () async {
      final deps = buildDeps((request) async => throw StateError('aucun appel attendu'));
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await expectLater(
        MessageService(deps.api).sendMessage(recipientDeveloperId: 7, content: '   '),
        throwsA(isA<ApiException>()),
      );
    });

    test('propage les erreurs 400 et 404 du serveur', () async {
      var status = 400;
      final deps = buildDeps((request) async {
        return jsonResponse(
          {'message': status == 400 ? 'Données invalides.' : 'Candidat introuvable.'},
          status,
        );
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await expectLater(
        MessageService(deps.api).sendMessage(recipientDeveloperId: 7, content: 'Bonjour'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 400)),
      );
      status = 404;
      await expectLater(
        MessageService(deps.api).sendMessage(recipientDeveloperId: 7, content: 'Bonjour'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });
  });

  group('écran envoi de message (US-37)', () {
    testWidgets('refuse contenu vide et bloque le double envoi pendant la requête',
        (tester) async {
      final completer = Completer<http.Response>();
      var calls = 0;
      final deps = buildDeps((request) {
        calls++;
        return completer.future;
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(
        MaterialApp(home: SendMessageScreen(deps: deps, developer: _developer)),
      );

      // Contenu vide refusé
      await tester.tap(find.byKey(const Key('message-send')));
      await tester.pumpAndSettle();
      expect(find.text('Le message ne peut pas être vide.'), findsOneWidget);
      expect(calls, 0);

      // Premier envoi valide -> bouton désactivé pendant l'attente
      await tester.enterText(find.byKey(const Key('message-content')), 'Bonjour Ada');
      await tester.tap(find.byKey(const Key('message-send')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('message-send')));
      await tester.pump();
      expect(calls, 1);

      completer.complete(jsonResponse({
        'id': 9,
        'senderOrganisationId': 2,
        'recipientDeveloperId': 7,
        'content': 'Bonjour Ada',
        'sentAt': '2026-12-23T12:00:00',
        'read': false,
      }, 201));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('message-success')), findsOneWidget);
    });

    testWidgets('affiche le message d’erreur sur 404', (tester) async {
      final deps = buildDeps((request) async {
        return jsonResponse({'message': 'Candidat introuvable.'}, 404);
      });
      deps.api.token = fakeJwt(expiry: inOneHour(), role: 'ORGANISATION');

      await tester.pumpWidget(
        MaterialApp(home: SendMessageScreen(deps: deps, developer: _developer)),
      );
      await tester.enterText(find.byKey(const Key('message-content')), 'Bonjour');
      await tester.tap(find.byKey(const Key('message-send')));
      await tester.pumpAndSettle();

      expect(find.text('Candidat introuvable.'), findsOneWidget);
    });
  });
}
