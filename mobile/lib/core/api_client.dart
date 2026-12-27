import 'dart:convert';

import 'package:http/http.dart' as http;

const String networkErrorMessage =
    'Impossible de contacter le serveur. Vérifiez votre connexion et que l’API est démarrée.';
const String sessionExpiredMessage = 'Votre session a expiré. Veuillez vous reconnecter.';

/// Erreur renvoyée par l'API ou par le réseau, avec un message affichable.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Client HTTP JSON de l'API DevOnDeck.
///
/// Les appels protégés (`authenticated: true`) ajoutent automatiquement
/// l'en-tête `Authorization: Bearer <token>`. Si le serveur répond 401 à un
/// appel protégé (jeton expiré ou révoqué), [onUnauthorized] est appelé.
class ApiClient {
  ApiClient({
    required String baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  })  : _baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl,
        _http = httpClient ?? http.Client();

  final String _baseUrl;
  final http.Client _http;
  final Duration timeout;

  /// Jeton JWT courant, renseigné par `AuthController`.
  String? token;

  /// Appelé quand un appel protégé reçoit un 401.
  void Function()? onUnauthorized;

  Future<dynamic> get(
    String path, {
    bool authenticated = false,
    String fallbackMessage = 'Une erreur est survenue.',
  }) {
    return _send('GET', path, authenticated: authenticated, fallbackMessage: fallbackMessage);
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
    String fallbackMessage = 'Une erreur est survenue.',
  }) {
    return _send(
      'POST',
      path,
      body: body,
      authenticated: authenticated,
      fallbackMessage: fallbackMessage,
    );
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = false,
    String fallbackMessage = 'Une erreur est survenue.',
  }) {
    return _send(
      'PUT',
      path,
      body: body,
      authenticated: authenticated,
      fallbackMessage: fallbackMessage,
    );
  }

  Future<dynamic> delete(
    String path, {
    bool authenticated = false,
    String fallbackMessage = 'Une erreur est survenue.',
  }) {
    return _send(
      'DELETE',
      path,
      authenticated: authenticated,
      fallbackMessage: fallbackMessage,
    );
  }

  Future<dynamic> putBytes(
    String path, {
    required List<int> body,
    required String contentType,
    bool authenticated = false,
    String fallbackMessage = 'Une erreur est survenue.',
  }) async {
    final response = await _sendRaw(
      'PUT',
      path,
      body: body,
      contentType: contentType,
      authenticated: authenticated,
      fallbackMessage: fallbackMessage,
    );
    return _decode(response);
  }

  Future<http.Response> getBytes(
    String path, {
    bool authenticated = false,
    String fallbackMessage = 'Une erreur est survenue.',
  }) {
    return _sendRaw(
      'GET',
      path,
      authenticated: authenticated,
      fallbackMessage: fallbackMessage,
    );
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    required bool authenticated,
    required String fallbackMessage,
  }) async {
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) headers['Content-Type'] = 'application/json';
    if (authenticated) {
      final current = token;
      if (current == null || current.isEmpty) {
        throw ApiException(sessionExpiredMessage, statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $current';
    }

    final response = await _perform(method, Uri.parse('$_baseUrl$path'), headers, body);
    final decoded = _decode(response);

    if (response.statusCode == 401 && authenticated) {
      onUnauthorized?.call();
      throw ApiException(sessionExpiredMessage, statusCode: 401);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(decoded, fallbackMessage),
        statusCode: response.statusCode,
      );
    }
    return decoded;
  }

  Future<http.Response> _sendRaw(
    String method,
    String path, {
    List<int>? body,
    String? contentType,
    required bool authenticated,
    required String fallbackMessage,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/pdf, application/json',
      if (contentType != null) 'Content-Type': contentType,
    };
    if (authenticated) {
      final current = token;
      if (current == null || current.isEmpty) {
        throw ApiException(sessionExpiredMessage, statusCode: 401);
      }
      headers['Authorization'] = 'Bearer $current';
    }

    final response = await _performRaw(
      method,
      Uri.parse('$_baseUrl$path'),
      headers,
      body,
    );
    if (response.statusCode == 401 && authenticated) {
      onUnauthorized?.call();
      throw ApiException(sessionExpiredMessage, statusCode: 401);
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _errorMessage(_decode(response), fallbackMessage),
        statusCode: response.statusCode,
      );
    }
    return response;
  }

  Future<http.Response> _performRaw(
    String method,
    Uri uri,
    Map<String, String> headers,
    List<int>? body,
  ) async {
    try {
      final Future<http.Response> request;
      switch (method) {
        case 'GET':
          request = _http.get(uri, headers: headers);
        case 'PUT':
          request = _http.put(uri, headers: headers, body: body);
        default:
          throw ArgumentError.value(method, 'method', 'Méthode HTTP non prise en charge.');
      }
      return await request.timeout(timeout);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException(networkErrorMessage);
    }
  }

  Future<http.Response> _perform(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) async {
    try {
      final encodedBody = body == null ? null : jsonEncode(body);
      final Future<http.Response> request;
      switch (method) {
        case 'GET':
          request = _http.get(uri, headers: headers);
        case 'POST':
          request = _http.post(uri, headers: headers, body: encodedBody);
        case 'PUT':
          request = _http.put(uri, headers: headers, body: encodedBody);
        case 'DELETE':
          request = _http.delete(uri, headers: headers);
        default:
          throw ArgumentError.value(method, 'method', 'Méthode HTTP non prise en charge.');
      }
      return await request.timeout(timeout);
    } catch (_) {
      throw ApiException(networkErrorMessage);
    }
  }

  /// Le serveur répond en UTF-8 sans préciser le charset : on décode soi-même
  /// pour ne pas abîmer les accents.
  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes, allowMalformed: true));
    } catch (_) {
      return null;
    }
  }

  /// Priorité au premier message d'erreur de champ (`fields`), sinon `message`.
  String _errorMessage(dynamic decoded, String fallback) {
    if (decoded is Map) {
      final fields = decoded['fields'];
      if (fields is Map && fields.isNotEmpty) {
        final first = fields.values.first;
        if (first is String && first.isNotEmpty) return first;
      }
      final message = decoded['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    return fallback;
  }
}
