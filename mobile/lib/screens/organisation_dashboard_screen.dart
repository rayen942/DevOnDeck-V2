import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../dashboard/dashboard_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import 'developers_screen.dart';
import 'organisation_applications_screen.dart';
import 'offres_screen.dart';

class OrganisationDashboardScreen extends StatefulWidget {
  const OrganisationDashboardScreen({
    super.key,
    required this.deps,
    this.onApplicationsChanged,
  });

  final AppDependencies deps;
  final VoidCallback? onApplicationsChanged;

  @override
  State<OrganisationDashboardScreen> createState() =>
      _OrganisationDashboardScreenState();
}

class _OrganisationDashboardScreenState
    extends State<OrganisationDashboardScreen> {
  late Future<OrganizationDashboardStats> _stats;

  @override
  void initState() {
    super.initState();
    _stats = widget.deps.dashboardService.getOrganizationDashboard();
  }

  void _reload() {
    setState(() {
      _stats = widget.deps.dashboardService.getOrganizationDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Espace organisation'),
        actions: [
          IconButton(
            key: const Key('org-dashboard-refresh'),
            tooltip: 'Actualiser',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<OrganizationDashboardStats>(
          future: _stats,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _refreshable([
                _heading(),
                const SizedBox(height: 24),
                const AppCard(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      Text('Chargement des statistiques...'),
                    ],
                  ),
                ),
              ]);
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _refreshable([
                _heading(),
                const SizedBox(height: 24),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        error is ApiException
                            ? error.message
                            : 'Impossible de charger le tableau de bord.',
                        style: const TextStyle(color: Color(0xFFB42318)),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('org-dashboard-retry'),
                        onPressed: _reload,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ]);
            }

            final stats = snapshot.requireData;
            return _refreshable([
              _heading(),
              const SizedBox(height: 24),
              const Text(
                'Statistiques de recrutement',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 12),
              _StatCard(
                key: const Key('stat-published-offers'),
                icon: Icons.work_outline,
                label: 'Offres publiées',
                description: 'Offres gérées par votre organisation',
                value: stats.publishedOffers,
              ),
              const SizedBox(height: 12),
              _StatCard(
                key: const Key('stat-candidates-contacted'),
                icon: Icons.people_outline,
                label: 'Candidats contactés',
                description: 'Développeurs uniques contactés',
                value: stats.candidatesContacted,
              ),
              const SizedBox(height: 12),
              _StatCard(
                key: const Key('stat-messages-sent'),
                icon: Icons.mail_outline,
                label: 'Messages envoyés',
                description: 'Messages envoyés depuis votre compte',
                value: stats.messagesSent,
              ),
              const SizedBox(height: 24),
              const Text(
                'Raccourcis',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 12),
              _ShortcutCard(
                key: const Key('dashboard-publish-offer'),
                title: 'Publier une offre',
                description:
                    'Ajoutez une opportunité pour attirer des candidats.',
                buttonLabel: 'Gérer mes offres',
                icon: Icons.work_outline,
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => OffresOrganisationScreen(deps: widget.deps),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ShortcutCard(
                key: const Key('dashboard-search-developers'),
                title: 'Rechercher des développeurs',
                description:
                    'Parcourez les profils disponibles et contactez-les.',
                buttonLabel: 'Rechercher des candidats',
                icon: Icons.search,
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => DevelopersScreen(deps: widget.deps),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ShortcutCard(
                key: const Key('dashboard-organisation-applications'),
                title: 'Gérer les candidatures',
                description: 'Consultez les profils intéressés par vos offres.',
                buttonLabel: 'Candidatures reçues',
                icon: Icons.assignment_outlined,
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => OrganisationApplicationsScreen(
                      deps: widget.deps,
                      onApplicationsChanged: widget.onApplicationsChanged,
                    ),
                  ),
                ),
              ),
            ]);
          },
        ),
      ),
    );
  }

  Widget _refreshable(List<Widget> children) => RefreshIndicator(
        onRefresh: () async => _reload(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: children,
        ),
      );

  Widget _heading() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tableau de bord',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: inkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Retrouvez vos indicateurs de recrutement et accédez rapidement à vos outils.',
            style: TextStyle(color: mutedColor),
          ),
        ],
      );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.description,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String description;
  final int value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon, size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(fontSize: 14, color: mutedColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value.toString(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: inkColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(fontSize: 12, color: mutedColor),
          ),
        ],
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    super.key,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.icon,
    required this.onPressed,
  });

  final String title;
  final String description;
  final String buttonLabel;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: inkColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(description, style: const TextStyle(color: mutedColor)),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
              ),
              onPressed: onPressed,
              icon: Icon(icon),
              label: Text(buttonLabel),
            ),
          ],
        ),
      );
}
