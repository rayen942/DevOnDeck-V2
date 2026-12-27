import 'dart:convert';

import 'package:devondeck_mobile/notifications/push_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'test_helpers.dart';

void main() {
  group('service notifications push (US-41)', () {
    test('enregistre le jeton FCM via POST /api/devices avec JWT uniquement', () async {
      late http.Request captured;
      final deps = buildDeps((request) async {
        captured = request;
        return jsonResponse({
          'id': 1,
          'token': 'fcm-abc',
          'createdAt': '2026-12-23T12:00:00',
        }, 200);
      });
      deps.api.token = fakeJwt(expiry: inOneHour());

      await PushService(deps.api).registerToken('  fcm-abc  ');

      expect(captured.method, 'POST');
      expect(captured.url.path, '/api/devices');
      expect(captured.headers['authorization'], startsWith('Bearer '));
      expect(jsonDecode(captured.body), {'token': 'fcm-abc'});
    });

    test('ignore un jeton vide sans appel réseau', () async {
      final deps = buildDeps((request) async => throw StateError('aucun appel attendu'));
      deps.api.token = fakeJwt(expiry: inOneHour());

      await PushService(deps.api).registerToken('   ');
    });
  });
}
