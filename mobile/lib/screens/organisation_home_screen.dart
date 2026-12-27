import 'dart:async';

import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../auth/auth_models.dart';
import '../core/api_client.dart';
import '../theme.dart';
import 'account_home_screen.dart';
import 'developers_screen.dart';
import 'home_shared_widgets.dart';
import 'offres_screen.dart';
import 'organisation_applications_screen.dart';
import 'organisation_dashboard_screen.dart';

/// Espace de l'organisation (affiché après connexion avec le rôle ORGANISATION).
class OrganisationHomeScreen extends StatefulWidget {
  const OrganisationHomeScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<OrganisationHomeScreen> createState() => _OrganisationHomeScreenState();
}

class _OrganisationHomeScreenState extends State<OrganisationHomeScreen> {
  int _currentIndex = 0;
  int _pendingApplicationsCount = 0;
  String? _pendingApplicationsError;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshPendingApplicationsCount());
  }

  Future<void> _refreshPendingApplicationsCount() async {
    try {
      final applications =
          await widget.deps.organisationApplicationService.listApplications();
      if (!mounted) return;
      setState(() {
        _pendingApplicationsCount = applications
            .where((application) => application.status == 'PENDING')
            .length;
        _pendingApplicationsError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _pendingApplicationsError =
          'Candidatures indisponibles : ${error.message}');
    } catch (_) {
      if (!mounted) return;
      setState(() => _pendingApplicationsError =
          'Impossible de charger le nombre de candidatures en attente.');
    }
  }

  void _onDestinationSelected(int index) {
    setState(() => _currentIndex = index);
    unawaited(_refreshPendingApplicationsCount());
  }

  void _notifyApplicationsChanged() {
    unawaited(_refreshPendingApplicationsCount());
  }

  Widget _buildActivePage() {
    switch (_currentIndex) {
      case 1:
        return OrganisationDashboardScreen(
          deps: widget.deps,
          onApplicationsChanged: _notifyApplicationsChanged,
        );
      case 2:
        return OffresOrganisationScreen(deps: widget.deps);
      case 3:
        return OrganisationApplicationsScreen(
          deps: widget.deps,
          onApplicationsChanged: _notifyApplicationsChanged,
        );
      case 4:
        return DevelopersScreen(deps: widget.deps);
      default:
        return AccountHomeScreen(
          deps: widget.deps,
          role: UserRole.organisation,
          title: 'Espace organisation',
          icon: Icons.business,
          message: 'Votre espace organisation est prêt.',
          onApplicationsChanged: _notifyApplicationsChanged,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      body: _buildActivePage(),
      bottomNavigationBar: navigationWithError(
        NavigationBar(
          key: const Key('organisation-bottom-nav'),
          selectedIndex: _currentIndex,
          onDestinationSelected: _onDestinationSelected,
          backgroundColor: Colors.white,
          indicatorColor: brandSoft,
          destinations: [
            const NavigationDestination(
              key: Key('nav-org-home'),
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_outlined, color: brandColor),
              label: 'Espace',
            ),
            const NavigationDestination(
              key: Key('nav-org-dashboard'),
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_outlined, color: brandColor),
              label: 'Tableau',
            ),
            const NavigationDestination(
              key: Key('nav-org-offers'),
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work_outline, color: brandColor),
              label: 'Offres',
            ),
            NavigationDestination(
              key: const Key('nav-org-applications'),
              icon: navigationIconWithCount(
                  Icons.assignment_outlined, _pendingApplicationsCount),
              selectedIcon: navigationIconWithCount(
                Icons.assignment_outlined,
                _pendingApplicationsCount,
                iconColor: brandColor,
              ),
              label: 'Candidatures',
            ),
            const NavigationDestination(
              key: Key('nav-org-developers'),
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people_outline, color: brandColor),
              label: 'Développeurs',
            ),
          ],
        ),
        _pendingApplicationsError,
      ),
    );
  }
}
