import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_dependencies.dart';
import '../applications/organisation_application_service.dart';
import '../core/api_client.dart';
import '../core/date_formatters.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';

class OrganisationApplicationsScreen extends StatefulWidget {
  const OrganisationApplicationsScreen({
    super.key,
    required this.deps,
    this.onApplicationsChanged,
  });

  final AppDependencies deps;
  final VoidCallback? onApplicationsChanged;

  @override
  State<OrganisationApplicationsScreen> createState() =>
      _OrganisationApplicationsScreenState();
}

class _OrganisationApplicationsScreenState
    extends State<OrganisationApplicationsScreen> {
  late Future<List<OrganisationApplication>> _applications;
  List<OrganisationApplication>? _loadedApplications;
  int? _updatingId;
  String? _actionError;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _applications = _fetchApplications();
  }

  Future<List<OrganisationApplication>> _fetchApplications() =>
      widget.deps.organisationApplicationService
          .listApplications()
          .then((applications) {
        _loadedApplications = applications;
        return applications;
      });

  void _loadApplications() {
    setState(() {
      _loadedApplications = null;
      _actionError = null;
      _successMessage = null;
      _applications = _fetchApplications();
    });
  }

  Future<void> _updateStatus(
      OrganisationApplication application, String status) async {
    setState(() {
      _updatingId = application.id;
      _actionError = null;
      _successMessage = null;
    });
    try {
      final updatedStatus = await widget.deps.organisationApplicationService
          .updateStatus(application.id, status);
      if (!mounted) return;
      setState(() {
        _loadedApplications = _loadedApplications
            ?.map((item) => item.id == application.id
                ? item.withStatus(updatedStatus)
                : item)
            .toList();
        _successMessage =
            'La candidature de ${application.developerFirstName} ${application.developerLastName} a été mise à jour.';
      });
      widget.onApplicationsChanged?.call();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _actionError = error is ApiException
            ? error.message
            : 'Impossible de mettre à jour cette candidature.';
      });
    } finally {
      if (mounted) setState(() => _updatingId = null);
    }
  }

  Future<void> _contactDeveloper(String email) async {
    try {
      final opened = await launchUrl(
        Uri(scheme: 'mailto', path: email),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Impossible d’ouvrir votre application de messagerie.')),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.message ??
                  'Impossible d’ouvrir votre application de messagerie.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Espace organisation'),
        actions: [
          IconButton(
            key: const Key('organisation-applications-refresh'),
            tooltip: 'Actualiser',
            onPressed: _loadApplications,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<OrganisationApplication>>(
          future: _applications,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return _pageList([
                _heading(),
                const SizedBox(height: 24),
                const AppCard(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'Chargement des candidatures...',
                          textAlign: TextAlign.center,
                        ),
                      ),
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
                            : 'Impossible de charger les candidatures.',
                        style: const TextStyle(color: errorRed),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        key: const Key('organisation-applications-retry'),
                        onPressed: _loadApplications,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              ]);
            }
            final applications = _loadedApplications ?? snapshot.requireData;
            if (applications.isEmpty) {
              return _pageList([
                _heading(),
                const SizedBox(height: 24),
                const AppCard(
                  child: Text(
                    'Vous n’avez pas encore reçu de candidature pour vos offres.',
                    key: Key('organisation-applications-empty'),
                    style: TextStyle(color: mutedColor),
                  ),
                ),
              ]);
            }
            return Column(
              children: [
                if (_successMessage != null)
                  _MessageBanner(
                    key: const Key('organisation-application-success'),
                    message: _successMessage!,
                    color: const Color(0xFF166534),
                    background: const Color(0xFFDCFCE7),
                  ),
                if (_actionError != null)
                  _MessageBanner(
                    key: const Key('organisation-application-error'),
                    message: _actionError!,
                    color: const Color(0xFF991B1B),
                    background: const Color(0xFFFEE2E2),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async => _loadApplications(),
                    child: ListView(
                      key: const Key('organisation-applications-list'),
                      padding: const EdgeInsets.all(20),
                      children: [
                        _heading(),
                        const SizedBox(height: 24),
                        for (final application in applications) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _OrganisationApplicationCard(
                              application: application,
                              updating: _updatingId == application.id,
                              anyUpdating: _updatingId != null,
                              onAccept: () =>
                                  _updateStatus(application, 'ACCEPTED'),
                              onReject: () =>
                                  _updateStatus(application, 'REJECTED'),
                              onContact: () =>
                                  _contactDeveloper(application.developerEmail),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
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
            'Candidatures reçues',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: inkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Consultez les candidatures déposées sur vos offres et mettez à jour leur statut.',
            style: TextStyle(color: mutedColor),
          ),
        ],
      );
}

class _OrganisationApplicationCard extends StatelessWidget {
  const _OrganisationApplicationCard({
    required this.application,
    required this.updating,
    required this.anyUpdating,
    required this.onAccept,
    required this.onReject,
    required this.onContact,
  });

  final OrganisationApplication application;
  final bool updating;
  final bool anyUpdating;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _statusColors(application.status);
    return AppCard(
      key: Key('organisation-application-card-${application.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(Icons.person_outline, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${application.developerFirstName} ${application.developerLastName}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    TextButton(
                      onPressed: onContact,
                      style: TextButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(application.developerEmail),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  application.statusLabel,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.work_outline, size: 18, color: brandColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  application.offer,
                  style: const TextStyle(fontSize: 14, color: inkColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 16, color: mutedColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Reçue le ${formatFrenchDate(application.appliedAt, includeTime: true)}',
                  style: const TextStyle(fontSize: 12, color: mutedColor),
                ),
              ),
            ],
          ),
          if (application.status == 'PENDING') ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: Key('application-accept-${application.id}'),
                  onPressed: anyUpdating ? null : onAccept,
                  icon: updating
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: const Text('Accepter'),
                ),
                OutlinedButton(
                  key: Key('application-reject-${application.id}'),
                  onPressed: anyUpdating ? null : onReject,
                  child: const Text('Refuser'),
                ),
              ],
            ),
          ],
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

class _MessageBanner extends StatelessWidget {
  const _MessageBanner({
    super.key,
    required this.message,
    required this.color,
    required this.background,
  });

  final String message;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(message,
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      );
}
