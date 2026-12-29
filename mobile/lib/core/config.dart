import 'package:flutter/foundation.dart' show kIsWeb;

/// URL de l'API DevOnDeck.
///
/// Par défaut, `localhost` dans un navigateur et `10.0.2.2` sur l'émulateur
/// Android. Le port peut être défini avec `API_PORT`. Pour un téléphone réel
/// ou une autre URL :
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
const String _apiPort = String.fromEnvironment(
  'API_PORT',
  defaultValue: '8080',
);

const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://${kIsWeb ? "localhost" : "10.0.2.2"}:$_apiPort',
);
