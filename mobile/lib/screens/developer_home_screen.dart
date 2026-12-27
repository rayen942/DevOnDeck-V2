import 'dart:async';

import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../auth/auth_models.dart';
import '../core/api_client.dart';
import '../theme.dart';
import 'account_home_screen.dart';
import 'developer_applications_screen.dart';
import 'developer_messages_screen.dart';
import 'developer_offers_screen.dart';
import 'developer_profile_screen.dart';
import 'home_shared_widgets.dart';

/// Espace du développeur avec barre de navigation inférieure unique (US-39).
class DeveloperHomeScreen extends StatefulWidget {
  const DeveloperHomeScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DeveloperHomeScreen> createState() => _DeveloperHomeScreenState();
}

class _DeveloperHomeScreenState extends State<DeveloperHomeScreen> {
  int _currentIndex = 0;
  int _unreadNotificationCount = 0;
  String? _notificationCountError;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshUnreadNotificationCount());
  }

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
    unawaited(_refreshUnreadNotificationCount());
  }

  Future<void> _refreshUnreadNotificationCount() async {
    try {
      final notifications =
          await widget.deps.notificationService.listNotifications();
      if (!mounted) return;
      setState(() {
        _unreadNotificationCount =
            notifications.where((notification) => !notification.read).length;
        _notificationCountError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _notificationCountError =
          'Notifications indisponibles : ${error.message}');
    } catch (_) {
      if (!mounted) return;
      setState(() => _notificationCountError =
          'Impossible de charger le nombre de notifications non lues.');
    }
  }

  Widget _buildActivePage() {
    switch (_currentIndex) {
      case 1:
        return DeveloperApplicationsScreen(deps: widget.deps);
      case 2:
        return DeveloperMessagesScreen(
          deps: widget.deps,
          onNotificationsChanged: () =>
              unawaited(_refreshUnreadNotificationCount()),
        );
      case 3:
        return DeveloperProfileScreen(deps: widget.deps);
      case 4:
        return DeveloperOffersScreen(deps: widget.deps);
      default:
        return AccountHomeScreen(
          deps: widget.deps,
          role: UserRole.developpeur,
          title: 'Espace développeur',
          icon: Icons.code,
          message:
              'Suivez votre profil et retrouvez rapidement vos messages et candidatures.',
          onOpenTab: _goToTab,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildActivePage(),
      bottomNavigationBar: navigationWithError(
        NavigationBar(
          key: const Key('developer-bottom-nav'),
          selectedIndex: _currentIndex,
          onDestinationSelected: _goToTab,
          backgroundColor: Colors.white,
          indicatorColor: brandSoft,
          destinations: [
            const NavigationDestination(
              key: Key('nav-dev-home'),
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_outlined, color: brandColor),
              label: 'Espace',
            ),
            const NavigationDestination(
              key: Key('nav-dev-applications'),
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work_outline, color: brandColor),
              label: 'Candidatures',
            ),
            NavigationDestination(
              key: const Key('nav-dev-messages'),
              icon: navigationIconWithCount(
                  Icons.mail_outline, _unreadNotificationCount),
              selectedIcon: navigationIconWithCount(
                Icons.mail_outline,
                _unreadNotificationCount,
                iconColor: brandColor,
              ),
              label: 'Messages',
            ),
            const NavigationDestination(
              key: Key('nav-dev-profile'),
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_outline, color: brandColor),
              label: 'Profil',
            ),
            const NavigationDestination(
              key: Key('nav-dev-offers'),
              icon: Icon(Icons.work_outline),
              selectedIcon: Icon(Icons.work_outline, color: brandColor),
              label: 'Offres',
            ),
          ],
        ),
        _notificationCountError,
      ),
    );
  }
}
