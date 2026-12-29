import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import 'login_screen.dart';
import 'signup_developer_screen.dart';
import 'signup_organisation_screen.dart';

/// Page d'accueil (visiteur non connecté) : version mobile de la page d'accueil
/// du site web. Elle mène à l'inscription (développeur / organisation) et à la connexion.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.deps});

  final AppDependencies deps;

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final compactHeader = MediaQuery.sizeOf(context).width < 380;
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        titleSpacing: 16,
        title: compactHeader
            ? Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: brandColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'D',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            : const BrandLogo(size: 32),
        actions: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 245),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    key: const Key('welcome-signup'),
                    onPressed: () =>
                        _open(context, SignupDeveloperScreen(deps: deps)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      textStyle: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    child: const Text('S’inscrire'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    key: const Key('welcome-login'),
                    onPressed: () => _open(context, LoginScreen(deps: deps)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      textStyle: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    child: const Text('Se connecter'),
                  ),
                ],
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: lineColor),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Hero(
                  onDeveloper: () =>
                      _open(context, SignupDeveloperScreen(deps: deps)),
                  onOrganisation: () =>
                      _open(context, SignupOrganisationScreen(deps: deps)),
                ),
                const _Benefits(),
                const _Steps(),
                _CallToAction(
                  onDeveloper: () =>
                      _open(context, SignupDeveloperScreen(deps: deps)),
                  onOrganisation: () =>
                      _open(context, SignupOrganisationScreen(deps: deps)),
                ),
                const _Footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.onDeveloper, required this.onOrganisation});

  final VoidCallback onDeveloper;
  final VoidCallback onOrganisation;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 64, 20, 64),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [brandSoft, canvasColor],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 2,
                      offset: Offset(0, 1))
                ],
              ),
              child: const Text(
                'Web et mobile',
                style: TextStyle(
                    color: brandColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Trouvez les développeurs qui correspondent à vos besoins, ou l’opportunité qui vous correspond.',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              height: 1.25,
              letterSpacing: -0.5,
              color: inkColor,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'DevOnDeck met en relation développeurs et organisations selon leurs compétences '
            'techniques, avec un pourcentage de correspondance calculé automatiquement.',
            style: TextStyle(fontSize: 18, height: 1.625, color: mutedColor),
          ),
          const SizedBox(height: 32),
          FilledButton(
            key: const Key('welcome-dev'),
            onPressed: onDeveloper,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Je suis développeur',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            key: const Key('welcome-org'),
            onPressed: onOrganisation,
            child: const Text('Je suis une organisation'),
          ),
          const SizedBox(height: 48),
          const _ProfilePreview(),
        ],
      ),
    );
  }
}

/// Illustration : carte profil avec compétences et pourcentage de correspondance.
class _ProfilePreview extends StatelessWidget {
  const _ProfilePreview();

  @override
  Widget build(BuildContext context) {
    const skills = [
      (
        'React',
        Icons.code,
        Color(0xFFF0F9FF),
        Color(0xFFBAE6FD),
        Color(0xFF0369A1)
      ),
      (
        'Spring Boot',
        Icons.dns_outlined,
        Color(0xFFECFDF5),
        Color(0xFFA7F3D0),
        Color(0xFF065F46)
      ),
      (
        'PostgreSQL',
        Icons.storage_outlined,
        Color(0xFFEEF2FF),
        Color(0xFFC7D2FE),
        Color(0xFF4338CA)
      ),
      (
        'Flutter',
        Icons.smartphone,
        Color(0xFFECFEFF),
        Color(0xFFA5F3FC),
        Color(0xFF155E75)
      ),
      (
        'Java',
        Icons.coffee_outlined,
        Color(0xFFFFFBEB),
        Color(0xFFFDE68A),
        Color(0xFF92400E)
      ),
    ];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: ExcludeSemantics(
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 68,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [brandDark, brandColor, Color(0xFF2587C9)],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: const Color(0x1AFFFFFF),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0x33FFFFFF)),
                          ),
                          child: const Icon(Icons.code,
                              color: Colors.white, size: 16),
                        ),
                        const SizedBox(width: 10),
                        const Flexible(
                          child: Text(
                            'DevOnDeck',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0x1AFFFFFF),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0x33FFFFFF)),
                          ),
                          child: const Text(
                            'PROFIL',
                            style: TextStyle(
                              color: Color(0xE6FFFFFF),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border:
                                    Border.all(color: Colors.white, width: 3),
                                gradient: const LinearGradient(
                                  colors: [brandColor, Color(0xFF48B4E8)],
                                ),
                              ),
                              child: const Icon(Icons.code,
                                  color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Développeur Full Stack',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w800),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                      radius: 3,
                                      backgroundColor: Color(0xFF10B981)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Disponible',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF047857),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final (name, icon, bg, border, fg) in skills)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(icon, size: 12, color: fg),
                                    const SizedBox(width: 4),
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: fg,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xB3F3F2EF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0x1A0A66C2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.percent,
                                      size: 16, color: brandColor),
                                  const SizedBox(width: 6),
                                  const Expanded(
                                    child: Text(
                                      'Exemple de correspondance',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: mutedColor,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: brandSoft,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Text(
                                      '87 %',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: brandColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: const LinearProgressIndicator(
                                  value: 0.87,
                                  minHeight: 8,
                                  backgroundColor: Color(0x1A0A66C2),
                                  color: brandColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Score indicatif basé sur les compétences',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: mutedColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits();

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        Icons.layers_outlined,
        'Un profil structuré',
        'Vos cinq langages principaux, vos frameworks et vos bibliothèques, présentés de façon claire et comparable.',
      ),
      (
        Icons.percent,
        'Un matching automatique',
        'Les compétences d’un profil sont comparées à celles d’une offre : un pourcentage de correspondance s’affiche.',
      ),
      (
        Icons.chat_bubble_outline,
        'Un contact direct',
        'Les organisations écrivent directement aux candidats par message ou notification, sans intermédiaire.',
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 80, 20, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pourquoi DevOnDeck ?',
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.4),
          ),
          const SizedBox(height: 8),
          const Text(
            'Une plateforme dédiée aux profils techniques, plutôt que des CV lus un par un.',
            style: TextStyle(fontSize: 18, color: mutedColor),
          ),
          const SizedBox(height: 40),
          for (final (icon, title, text) in items) ...[
            SizedBox(
              width: double.infinity,
              child: AppCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBadge(icon),
                    const SizedBox(height: 16),
                    Text(title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(text,
                        style: const TextStyle(
                            fontSize: 16, height: 1.625, color: mutedColor)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (
        Icons.person_add_alt_1,
        'Créez votre profil',
        'Inscrivez-vous et renseignez vos langages, compétences et biographie.'
      ),
      (
        Icons.search,
        'Soyez repéré',
        'Les organisations recherchent et filtrent les développeurs par compétences.'
      ),
      (
        Icons.layers_outlined,
        'Valorisez vos compétences',
        'Présentez clairement vos langages, frameworks et bibliothèques.'
      ),
    ];
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 80, 20, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Comment ça marche',
            style: TextStyle(
                fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.4),
          ),
          const SizedBox(height: 40),
          for (var i = 0; i < steps.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                      color: brandColor, shape: BoxShape.circle),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(steps[i].$1, color: brandColor, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              steps[i].$2,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i].$3,
                        style: const TextStyle(
                            fontSize: 16, height: 1.625, color: mutedColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < steps.length - 1) const SizedBox(height: 32),
          ],
        ],
      ),
    );
  }
}

class _CallToAction extends StatelessWidget {
  const _CallToAction(
      {required this.onDeveloper, required this.onOrganisation});

  final VoidCallback onDeveloper;
  final VoidCallback onOrganisation;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 80, 16, 80),
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [brandDark, brandColor],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Prêt à démarrer avec DevOnDeck ?',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            const Text(
              'Créez votre profil développeur ou votre espace organisation en quelques minutes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xD9FFFFFF), fontSize: 18, height: 1.5),
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: onDeveloper,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: brandColor,
              ),
              child: const Text('Créer mon profil développeur'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onOrganisation,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0x99FFFFFF)),
              ),
              child: const Text('Créer mon espace organisation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: const Column(
        children: [
          BrandLogo(size: 32),
          SizedBox(height: 12),
          Text(
            'La plateforme qui met en relation développeurs et organisations selon leurs compétences techniques.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.5, color: mutedColor),
          ),
          SizedBox(height: 16),
          Text(
            '© 2026 DevOnDeck. Tous droits réservés.',
            style: TextStyle(fontSize: 13, color: mutedColor),
          ),
        ],
      ),
    );
  }
}
