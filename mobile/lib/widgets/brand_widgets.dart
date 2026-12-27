import 'package:flutter/material.dart';

import '../theme.dart';

/// Logo DevOnDeck : carré « D » + nom, comme dans l'en-tête du site web.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 36, this.light = false});

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: light ? Colors.white : brandColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'D',
              style: TextStyle(
                color: light ? brandColor : Colors.white,
                fontSize: size * 0.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text.rich(
            TextSpan(
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
                color: light ? Colors.white : inkColor,
              ),
              children: [
                const TextSpan(text: 'DevOn'),
                TextSpan(
                  text: 'Deck',
                  style: TextStyle(color: light ? const Color(0xCCFFFFFF) : brandColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Fond des pages d'authentification (dégradés bleutés du site web).
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF7FAFF),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.64, -0.56),
                radius: 1.0,
                colors: [Color(0x73BFDBFE), Color(0x00BFDBFE)],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.64, 0.56),
                radius: 1.0,
                colors: [Color(0x61BFDBFE), Color(0x00BFDBFE)],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.16, -0.84),
                radius: 1.0,
                colors: [Color(0x29C4B5FD), Color(0x00C4B5FD)],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.04, 0.12),
                radius: 1.0,
                colors: [Color(0x213B82F6), Color(0x003B82F6)],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

const List<BoxShadow> _cardShadow = [
  BoxShadow(color: Color(0x0F000000), blurRadius: 2, offset: Offset(0, 1)),
  BoxShadow(color: Color(0x140A66C2), blurRadius: 24, offset: Offset(0, 8)),
];

const List<BoxShadow> _glowShadow = [
  BoxShadow(color: Color(0x1F004182), blurRadius: 40, offset: Offset(0, 16)),
  BoxShadow(color: Color(0x240A66C2), blurRadius: 30),
];

/// Carte blanche arrondie (composant `Card` du site web).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.glow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Halo bleu utilisé par les cartes de formulaire d'authentification.
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: glow ? const Color(0x1F0A66C2) : lineColor),
        boxShadow: glow ? _glowShadow : _cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: child,
      ),
    );
  }
}

/// Pastille d'icône (fond bleu clair) utilisée dans les cartes.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.size = 48});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: brandSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: brandColor, size: size * 0.5),
    );
  }
}
