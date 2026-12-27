/// URL de l'API DevOnDeck.
///
/// Par défaut : `10.0.2.2`, l'adresse sous laquelle l'émulateur Android voit
/// le `localhost` de l'ordinateur. Pour un téléphone réel ou un autre
/// environnement :
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8080
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2:8080',
);
