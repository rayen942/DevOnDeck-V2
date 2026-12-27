import 'package:flutter/material.dart';

import '../theme.dart';

/// Seuils identiques au composant web `MatchBadge.jsx`.
const int highMatchThreshold = 75;
const int mediumMatchThreshold = 50;

class MatchBadge extends StatelessWidget {
  const MatchBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final normalized = percent.clamp(0, 100);
    final Color background;
    final Color border;
    final Color foreground;
    final IconData icon;

    if (normalized >= highMatchThreshold) {
      background = const Color(0xFFECFDF5);
      border = const Color(0xFF6EE7B7);
      foreground = const Color(0xFF064E3B);
      icon = Icons.check_circle_outline;
    } else if (normalized >= mediumMatchThreshold) {
      background = const Color(0xFFFFFBEB);
      border = const Color(0xFFFCD34D);
      foreground = const Color(0xFF78350F);
      icon = Icons.trending_up;
    } else {
      background = const Color(0xFFF3F4F6);
      border = lineColor;
      foreground = inkColor;
      icon = Icons.remove_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 4),
          Text(
            'Correspondance : $normalized %',
            style: TextStyle(
              color: foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
