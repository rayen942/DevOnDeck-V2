import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../applications/application_service.dart';
import '../core/api_client.dart';
import '../core/date_formatters.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';

class DeveloperApplicationsScreen extends StatefulWidget {
  const DeveloperApplicationsScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DeveloperApplicationsScreen> createState() =>
      _DeveloperApplicationsScreenState();
}

class _DeveloperApplicationsScreenState
    extends State<DeveloperApplicationsScreen> {
  late Future<List<DeveloperApplication>> _applications;

  @override
  void initState() {
    super.initState();
    _applications = widget.deps.applicationService.listApplications();
  }

  void _reload() {
    setState(() {
      _applications = widget.deps.applicationService.listApplications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Espace développeur'),
        actions: [
          IconButton(
            key: const Key('applications-refresh'),
            tooltip: 'Actualiser',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<DeveloperApplication>>(
          future: _applications,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _pageList([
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
                      Text('Chargement des candidatures...'),
                    ],
                  ),
                ),
              ]);
            }
            if (snapshot.hasError) {
              final error = snapshot.error;
              return _pageList([
                _heading(),
                const SizedBox(height: 24),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        error is ApiException
                            ? error.message
                            : 'Impossible de charger vos candidatures.',
                        style: const TextStyle(color: errorRed),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('applications-retry'),
                        onPressed: _reload,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ]);
            }
            final applications = snapshot.requireData;
            if (applications.isEmpty) {
              return _pageList([
                _heading(),
                const SizedBox(height: 24),
                const AppCard(
                  child: Text(
                    'Vous n’avez pas encore postulé à une offre.',
                    key: Key('applications-empty'),
                    style: TextStyle(color: mutedColor),
                  ),
                ),
              ]);
            }
            return _pageList([
              _heading(),
              const SizedBox(height: 24),
              for (final application in applications) ...[
                _ApplicationCard(application: application),
                const SizedBox(height: 12),
              ],
            ]);
          },
        ),
      ),
    );
  }

  Widget _pageList(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: children,
      );

  Widget _heading() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suivi de mes candidatures',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: inkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Consultez les offres auxquelles vous avez postulé et les réponses des organisations.',
            style: TextStyle(color: mutedColor),
          ),
        ],
      );
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.application});

  final DeveloperApplication application;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = _statusColors(application.status);
    return AppCard(
      key: Key('application-card-${application.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(Icons.work_outline, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.offer,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      application.organisation,
                      style: const TextStyle(fontSize: 14, color: mutedColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              Text(
                'Candidature envoyée le ${formatFrenchDate(application.appliedAt, includeTime: true)}',
                style: const TextStyle(fontSize: 12, color: mutedColor),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  application.statusLabel,
                  style: TextStyle(
                    color: fg,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  (Color, Color) _statusColors(String status) {
    switch (status) {
      case 'PENDING':
        return (const Color(0xFFFEF3C7), const Color(0xFF92400E));
      case 'ACCEPTED':
        return (const Color(0xFFDCFCE7), const Color(0xFF166534));
      case 'REJECTED':
        return (const Color(0xFFFEE2E2), const Color(0xFF991B1B));
      default:
        return (const Color(0xFFF3F4F6), inkColor);
    }
  }
}
