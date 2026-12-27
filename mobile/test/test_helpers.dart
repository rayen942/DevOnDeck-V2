import 'dart:convert';

import 'package:devondeck_mobile/app_dependencies.dart';
import 'package:devondeck_mobile/auth/token_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Réponse JSON en UTF-8 (comme le serveur Spring).
http.Response jsonResponse(Object? body, int status) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// Faux JWT (non signé) avec une date d'expiration, suffisant pour l'application
/// qui ne lit que `exp`.
String fakeJwt({required DateTime expiry, String role = 'DEVELOPPEUR'}) {
  String encode(Map<String, Object?> data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  return '${encode({'alg': 'HS256'})}.'
      '${encode({'sub': '1', 'email': 'ada@example.com', 'role': role, 'exp': expiry.millisecondsSinceEpoch ~/ 1000})}.'
      'signature';
}

DateTime inOneHour() => DateTime.now().add(const Duration(hours: 1));

DateTime oneHourAgo() => DateTime.now().subtract(const Duration(hours: 1));

/// Dépendances de l'application branchées sur un faux serveur.
AppDependencies buildDeps(
  Future<http.Response> Function(http.Request request) handler, {
  MemoryTokenStorage? storage,
}) {
  return AppDependencies.create(
    httpClient: MockClient(handler),
    storage: storage ?? MemoryTokenStorage(),
    baseUrl: 'http://test',
  );
}
