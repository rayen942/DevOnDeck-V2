import 'package:flutter/material.dart';

import 'app_dependencies.dart';
import 'auth/auth_controller.dart';
import 'auth/auth_models.dart';
import 'auth/auth_routes.dart';
import 'screens/home_screens.dart';
import 'screens/signup_developer_screen.dart';
import 'screens/signup_organisation_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

/// Racine de l'application.
///
/// Navigation protégée : l'écran affiché dépend uniquement de l'état de la
/// session ([AuthStatus]) et du rôle. Dès que la session change (connexion,
/// déconnexion, jeton expiré), tous les écrans empilés par-dessus l'écran
/// principal sont retirés : après une déconnexion, on ne peut plus revenir
/// à un écran réservé avec le bouton retour.
class DevOnDeckApp extends StatefulWidget {
  const DevOnDeckApp({super.key, required this.deps, this.navigatorKey});

  final AppDependencies deps;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<DevOnDeckApp> createState() => _DevOnDeckAppState();
}

class _DevOnDeckAppState extends State<DevOnDeckApp> {
  late final GlobalKey<NavigatorState> _navigatorKey =
      widget.navigatorKey ?? GlobalKey<NavigatorState>();
  AuthStatus? _lastStatus;
  UserRole? _lastRole;

  @override
  void initState() {
    super.initState();
    widget.deps.auth.addListener(_onAuthChanged);
    widget.deps.auth.restore();
  }

  @override
  void dispose() {
    widget.deps.auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    final auth = widget.deps.auth;
    final role = auth.session?.role;
    final changed = auth.status != _lastStatus || role != _lastRole;
    _lastStatus = auth.status;
    _lastRole = role;
    if (!changed) return;
    if (auth.status == AuthStatus.authenticated) {
      widget.deps.pushService.syncTokenWithBackend();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    });
  }

  Widget _homeFor(AuthController auth) {
    switch (auth.status) {
      case AuthStatus.unknown:
        return const SplashScreen(key: ValueKey('splash'));
      case AuthStatus.unauthenticated:
        return WelcomeScreen(key: const ValueKey('welcome'), deps: widget.deps);
      case AuthStatus.authenticated:
        // Redirection selon le rôle.
        if (auth.session?.role == UserRole.organisation) {
          return OrganisationHomeScreen(
            key: const ValueKey('organisation-home'),
            deps: widget.deps,
          );
        }
        return DeveloperHomeScreen(
            key: const ValueKey('developer-home'), deps: widget.deps);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevOnDeck',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      navigatorKey: _navigatorKey,
      routes: {
        AuthRoutes.signupDeveloper: (_) =>
            SignupDeveloperScreen(deps: widget.deps),
        AuthRoutes.signupOrganisation: (_) =>
            SignupOrganisationScreen(deps: widget.deps),
      },
      scaffoldMessengerKey: widget.deps.pushService.messengerKey,
      home: ListenableBuilder(
        listenable: widget.deps.auth,
        builder: (context, _) => _homeFor(widget.deps.auth),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
