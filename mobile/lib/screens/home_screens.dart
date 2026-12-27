import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../auth/auth_models.dart';
import '../core/api_client.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'developer_profile_screen.dart';
import 'offres_screen.dart';

/// Espace du développeur (affiché après connexion avec le rôle DEVELOPPEUR).
class DeveloperHomeScreen extends StatelessWidget {
  const DeveloperHomeScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    return AccountHomeScreen(
      deps: deps,
      role: UserRole.developpeur,
      title: 'Espace développeur',
      icon: Icons.code,
      message: 'Votre espace développeur est prêt.',
    );
  }
}

/// Espace de l'organisation (affiché après connexion avec le rôle ORGANISATION).
class OrganisationHomeScreen extends StatelessWidget {
  const OrganisationHomeScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  Widget build(BuildContext context) {
    return AccountHomeScreen(
      deps: deps,
      role: UserRole.organisation,
      title: 'Espace organisation',
      icon: Icons.business,
      message: 'Votre espace organisation est prêt.',
    );
  }
}

/// Page d'accueil protégée : charge le compte via `GET /api/auth/me`
/// (appel authentifié par le jeton) et propose la déconnexion.
class AccountHomeScreen extends StatefulWidget {
  const AccountHomeScreen({
    super.key,
    required this.deps,
    required this.role,
    required this.title,
    required this.icon,
    required this.message,
  });

  final AppDependencies deps;
  final UserRole role;
  final String title;
  final IconData icon;
  final String message;

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen> {
  late Future<CurrentUser> _user;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _user = widget.deps.authService.currentUser();
  }

  void _reload() {
    setState(() => _user = widget.deps.authService.currentUser());
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await widget.deps.auth.logout();
    // Après la déconnexion, l'application affiche la page d'accueil
    // et ce widget est retiré : rien d'autre à faire ici.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        titleSpacing: 16,
        title: const BrandLogo(size: 32),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: OutlinedButton.icon(
              key: const Key('logout-button'),
              onPressed: _loggingOut ? null : _logout,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              icon: _loggingOut
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout, size: 16),
              label: Text(_loggingOut ? 'Déconnexion…' : 'Déconnexion'),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: lineColor),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: FutureBuilder<CurrentUser>(
                future: _user,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ErrorBanner(
                          error is ApiException ? error.message : 'Impossible de charger votre compte.',
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(onPressed: _reload, child: const Text('Réessayer')),
                      ],
                    );
                  }
                  final user = snapshot.requireData;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [brandDark, brandColor],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0x26FFFFFF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(widget.icon, color: Colors.white, size: 26),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              widget.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.message,
                              style: const TextStyle(color: Color(0xD9FFFFFF), fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppCard(
                        child: Row(
                          children: [
                            const IconBadge(Icons.mail_outline, size: 44),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.email,
                                    key: const Key('home-email'),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Connecté en tant que ${widget.role.label.toLowerCase()}',
                                    style: const TextStyle(fontSize: 14, color: mutedColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (widget.role == UserRole.developpeur)
                        FilledButton.icon(
                          key: const Key('home-profile'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => DeveloperProfileScreen(deps: widget.deps),
                            ),
                          ),
                          icon: const Icon(Icons.person_outline),
                          label: const Text('Mon profil'),
                        )
                      else ...[
                        FilledButton.icon(
                          key: const Key('home-publish-offer'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => OffreFormScreen(deps: widget.deps),
                            ),
                          ),
                          icon: const Icon(Icons.add_business_outlined),
                          label: const Text('Publier une offre'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('home-my-offers'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => OffresOrganisationScreen(deps: widget.deps),
                            ),
                          ),
                          icon: const Icon(Icons.work_outline),
                          label: const Text('Mes offres'),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
