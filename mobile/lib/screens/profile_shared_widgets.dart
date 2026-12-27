import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class ProfileResult<T> {
  const ProfileResult({this.value, this.error});

  final T? value;
  final Object? error;
}

Future<ProfileResult<T>> captureProfileRequest<T>(Future<T> request) async {
  try {
    return ProfileResult(value: await request);
  } on ApiException catch (error) {
    return ProfileResult(error: error);
  }
}

class ProfileCardHeading extends StatelessWidget {
  const ProfileCardHeading({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.actionLabel,
    this.actionKey,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? actionLabel;
  final Key? actionKey;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBadge(icon, size: 42),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(subtitle, style: const TextStyle(color: mutedColor)),
            ],
          ),
        ),
        if (onAction != null)
          IconButton(
            key: actionKey,
            tooltip: actionLabel ?? 'Modifier',
            onPressed: onAction,
            icon: const Icon(Icons.edit_outlined),
          ),
      ],
    );
  }
}

class ProfileValue extends StatelessWidget {
  const ProfileValue({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: mutedColor,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(value, softWrap: true),
      ],
    );
  }
}

class ProfileRetryError extends StatelessWidget {
  const ProfileRetryError({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = error is ApiException
        ? (error as ApiException).message
        : 'Une erreur est survenue pendant le chargement.';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ErrorBanner(message),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Réessayer')),
          ],
        ),
      ),
    );
  }
}
