import 'package:flutter/material.dart';

import '../dashboard/dashboard_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';

Widget navigationIconWithCount(IconData icon, int count, {Color? iconColor}) {
  return Badge(
    isLabelVisible: count > 0,
    label: Text(count > 99 ? '99+' : '$count'),
    child: Icon(icon, color: iconColor),
  );
}

Widget navigationWithError(NavigationBar navigationBar, String? error) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (error != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: errorRed, fontSize: 12),
          ),
        ),
      navigationBar,
    ],
  );
}

class DeveloperStatsSection extends StatelessWidget {
  const DeveloperStatsSection({
    super.key,
    required this.loading,
    required this.stats,
    required this.error,
    required this.onRetry,
  });

  final bool loading;
  final DeveloperDashboardStats? stats;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const AppCard(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }
    if (error != null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              error!,
              style: const TextStyle(color: errorRed, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                  onPressed: onRetry, child: const Text('Réessayer')),
            ),
          ],
        ),
      );
    }
    final data = stats;
    if (data == null) return const SizedBox.shrink();
    return Column(
      children: [
        AppCard(
          key: const Key('dev-stat-completion'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Complétion du profil',
                      style: TextStyle(fontSize: 14, color: mutedColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${data.profileCompletionPercentage} %',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: inkColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: data.profileCompletionPercentage / 100.0,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE5E7EB),
                  color: brandColor,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Complétez vos informations, compétences et expériences pour améliorer votre profil.',
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          key: const Key('dev-stat-unread'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(Icons.notifications_outlined, size: 42),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Messages non lus',
                      style: TextStyle(fontSize: 14, color: mutedColor),
                    ),
                  ),
                  Text(
                    '${data.unreadMessages}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: inkColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Les messages reçus des organisations apparaissent dans votre boîte de réception.',
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class DashboardShortcutCard extends StatelessWidget {
  const DashboardShortcutCard({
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
