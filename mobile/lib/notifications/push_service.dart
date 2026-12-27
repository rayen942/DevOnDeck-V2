import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../core/api_client.dart';

/// Handler exécuté par Firebase quand une notification arrive en arrière-plan.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase non configuré sur cet environnement.
  }
}

/// Service minimal de notifications push FCM (US-41).
///
/// Ne bloque jamais l'application si Firebase n'est pas encore configuré
/// (`google-services.json` absent) ou si l'utilisateur refuse l'autorisation.
class PushService {
  PushService(this._api, {GlobalKey<ScaffoldMessengerState>? messengerKey})
      : messengerKey = messengerKey ?? GlobalKey<ScaffoldMessengerState>();

  final ApiClient _api;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  bool _initialized = false;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;

  /// Enregistre le jeton FCM auprès de `POST /api/devices`.
  Future<void> registerToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    await _api.post(
      '/api/devices',
      authenticated: true,
      body: {'token': trimmed},
      fallbackMessage: 'Impossible d’enregistrer l’appareil.',
    );
  }

  /// Initialise Firebase, demande la permission (Android 13+) et écoute les
  /// messages reçus application ouverte.
  Future<void> init() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      _foregroundSubscription = FirebaseMessaging.onMessage.listen(_showForegroundNotification);
      _initialized = true;
    } catch (_) {
      // Firebase non configuré (ex. google-services.json manquant) : mode dégradé sans crash.
    }
  }

  /// À appeler après connexion (ou restauration d'une session valide) :
  /// envoie le jeton courant et s'abonne à son renouvellement.
  Future<void> syncTokenWithBackend() async {
    if (!_initialized) {
      await init();
    }
    if (!_initialized) return;
    try {
      final messaging = FirebaseMessaging.instance;
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await registerToken(token);
      }
      await _tokenSubscription?.cancel();
      // ignore: deprecated_member_use
      _tokenSubscription = messaging.onTokenRefresh.listen((newToken) {
        registerToken(newToken).catchError((_) {});
      });
    } catch (_) {
      // Ne bloque jamais la connexion utilisateur.
    }
  }

  void _showForegroundNotification(RemoteMessage message) {
    final title = message.notification?.title ?? 'Notification';
    final body = message.notification?.body;
    final text = (body == null || body.isEmpty) ? title : '$title : $body';
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void dispose() {
    _tokenSubscription?.cancel();
    _foregroundSubscription?.cancel();
  }
}
