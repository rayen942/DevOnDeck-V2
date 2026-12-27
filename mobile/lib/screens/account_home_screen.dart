import 'dart:async';

import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../auth/auth_models.dart';
import '../core/api_client.dart';
import '../dashboard/dashboard_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'developer_applications_screen.dart';
import 'developer_messages_screen.dart';
import 'developer_offers_screen.dart';
import 'developer_profile_screen.dart';
import 'developers_screen.dart';
import 'home_shared_widgets.dart';
import 'offres_screen.dart';
import 'organisation_applications_screen.dart';
import 'organisation_dashboard_screen.dart';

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
    this.onOpenTab,
    this.onApplicationsChanged,
  });

  final AppDependencies deps;
  final UserRole role;
  final String title;
  final IconData icon;
  final String message;
  final ValueChanged<int>? onOpenTab;
  final VoidCallback? onApplicationsChanged;

  @override
  State<AccountHomeScreen> createState() => _AccountHomeScreenState();
}

class _AccountHomeScreenState extends State<AccountHomeScreen> {
  late Future<CurrentUser> _user;
  String? _accountName;
  String? _accountNameError;
  bool _accountNameLoading = false;
  DeveloperDashboardStats? _devDashboardStats;
  String? _devDashboardError;
  bool _devDashboardLoading = false;
  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _user = widget.deps.authService.currentUser();
    if (widget.role == UserRole.organisation ||
        widget.role == UserRole.developpeur) {
      _accountNameLoading = true;
      unawaited(_loadAccountName());
    }
    if (widget.role == UserRole.developpeur) {
      _loadDevDashboard();
    }
  }

  Future<void> _loadAccountName() async {
    try {
      final name = widget.role == UserRole.organisation
          ? (await widget.deps.organisationProfileService.getProfile())
              .raisonSociale
          : await widget.deps.profileService.getAccount().then(
                (account) => '${account.prenom} ${account.nom}'.trim(),
              );
      if (!mounted) return;
      setState(() {
        _accountName = name;
        _accountNameError = null;
        _accountNameLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _accountNameError = error.message;
        _accountNameLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _accountNameError = widget.role == UserRole.organisation
            ? 'Impossible de charger le nom de l’organisation.'
            : 'Impossible de charger votre nom.';
        _accountNameLoading = false;
      });
    }
  }

  void _reload() {
    setState(() {
      _user = widget.deps.authService.currentUser();
      if (widget.role == UserRole.organisation ||
          widget.role == UserRole.developpeur) {
        _accountNameLoading = true;
        _accountNameError = null;
      }
    });
    if (widget.role == UserRole.organisation ||
        widget.role == UserRole.developpeur) {
      unawaited(_loadAccountName());
    }
    if (widget.role == UserRole.developpeur) {
      _loadDevDashboard();
    }
  }

  Widget _buildAccountHeading() {
    const titleStyle = TextStyle(
      color: Colors.white,
      fontSize: 28,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.5,
    );
    if (widget.role != UserRole.organisation &&
        widget.role != UserRole.developpeur) {
      return Text(widget.title, style: titleStyle);
    }
    final name = _accountName?.trim() ?? '';
    final hasName = name.isNotEmpty;
    final nameKey = widget.role == UserRole.organisation
        ? const Key('organisation-home-name')
        : const Key('developer-home-name');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasName) Text(name, key: nameKey, style: titleStyle),
        Text(
          widget.title,
          style: hasName
              ? const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                )
              : titleStyle,
        ),
        if (_accountNameError != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _accountNameError!,
              style: const TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 12,
              ),
            ),
          )
        else if (_accountNameLoading && !hasName)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _loadDevDashboard() async {
    setState(() {
      _devDashboardLoading = true;
      _devDashboardError = null;
    });
    try {
      final stats = await widget.deps.dashboardService.getDeveloperDashboard();
      if (!mounted) return;
      setState(() {
        _devDashboardStats = stats;
        _devDashboardLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _devDashboardError = error.message;
        _devDashboardLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _devDashboardError = 'Impossible de charger vos indicateurs.';
        _devDashboardLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    setState(() => _loggingOut = true);
    await widget.deps.auth.logout();
  }

  void _openDeveloperDestination(int tabIndex, Widget fallback) {
    if (widget.onOpenTab != null) {
      widget.onOpenTab!(tabIndex);
    } else {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => fallback),
      );
    }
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
                textStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
                          error is ApiException
                              ? error.message
                              : 'Impossible de charger votre compte.',
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton(
                            onPressed: _reload, child: const Text('Réessayer')),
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
                              child: Icon(widget.icon,
                                  color: Colors.white, size: 26),
                            ),
                            const SizedBox(height: 16),
                            _buildAccountHeading(),
                            const SizedBox(height: 8),
                            Text(
                              widget.message,
                              style: const TextStyle(
                                  color: Color(0xD9FFFFFF), fontSize: 16),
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
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Connecté en tant que ${widget.role.label.toLowerCase()}',
                                    style: const TextStyle(
                                        fontSize: 14, color: mutedColor),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (widget.role == UserRole.developpeur) ...[
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Mon tableau de bord',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: inkColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DeveloperStatsSection(
                          loading: _devDashboardLoading,
                          stats: _devDashboardStats,
                          error: _devDashboardError,
                          onRetry: _loadDevDashboard,
                        ),
                        const SizedBox(height: 16),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Raccourcis',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: inkColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DashboardShortcutCard(
                          key: const Key('home-profile'),
                          title: 'Mettre à jour mon profil',
                          description:
                              'Ajoutez vos compétences, expériences et coordonnées.',
                          buttonLabel: 'Modifier mon profil',
                          icon: Icons.person_outline,
                          onPressed: () => _openDeveloperDestination(
                            3,
                            DeveloperProfileScreen(deps: widget.deps),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DashboardShortcutCard(
                          key: const Key('home-messages'),
                          title: 'Messages et candidatures',
                          description:
                              'Consultez les organisations qui vous ont contacté.',
                          buttonLabel: 'Ouvrir mes messages',
                          icon: Icons.mail_outline,
                          onPressed: () => _openDeveloperDestination(
                            2,
                            DeveloperMessagesScreen(deps: widget.deps),
                          ),
                        ),
                        const SizedBox(height: 12),
                        DashboardShortcutCard(
                          key: const Key('home-developer-offers'),
                          title: 'Trouver une opportunité',
                          description:
                              'Parcourez les offres publiées par les organisations.',
                          buttonLabel: 'Parcourir les offres',
                          icon: Icons.work_outline,
                          onPressed: () => _openDeveloperDestination(
                            4,
                            DeveloperOffersScreen(deps: widget.deps),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            key: const Key('home-developer-applications'),
                            onPressed: () => _openDeveloperDestination(
                              1,
                              DeveloperApplicationsScreen(deps: widget.deps),
                            ),
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Suivre mes candidatures'),
                          ),
                        ),
                      ] else ...[
                        FilledButton.icon(
                          key: const Key('home-org-dashboard'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => OrganisationDashboardScreen(
                                deps: widget.deps,
                                onApplicationsChanged:
                                    widget.onApplicationsChanged,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.dashboard_outlined),
                          label: const Text('Tableau de bord'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('home-publish-offer'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OffreFormScreen(deps: widget.deps),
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
                              builder: (_) =>
                                  OffresOrganisationScreen(deps: widget.deps),
                            ),
                          ),
                          icon: const Icon(Icons.work_outline),
                          label: const Text('Mes offres'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('home-developers'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  DevelopersScreen(deps: widget.deps),
                            ),
                          ),
                          icon: const Icon(Icons.people_outline),
                          label: const Text('Développeurs disponibles'),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const Key('home-org-applications'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => OrganisationApplicationsScreen(
                                deps: widget.deps,
                                onApplicationsChanged:
                                    widget.onApplicationsChanged,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.assignment_outlined),
                          label: const Text('Candidatures reçues'),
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
