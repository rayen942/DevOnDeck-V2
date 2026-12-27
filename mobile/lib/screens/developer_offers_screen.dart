import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../applications/application_service.dart';
import '../core/api_client.dart';
import '../core/date_formatters.dart';
import '../offres/developer_offer_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'developer_applications_screen.dart';

class DeveloperOffersScreen extends StatefulWidget {
  const DeveloperOffersScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DeveloperOffersScreen> createState() => _DeveloperOffersScreenState();
}

class _DeveloperOffersScreenState extends State<DeveloperOffersScreen> {
  late Future<void> _load;
  List<DeveloperOffer> _offers = [];
  Set<int> _appliedOfferIds = {};
  String? _error;
  String? _applyError;
  String? _successMessage;
  int? _applyingOfferId;

  @override
  void initState() {
    super.initState();
    _load = _loadOffers();
  }

  Future<void> _loadOffers() async {
    try {
      final results = await Future.wait<Object>([
        widget.deps.developerOfferService.listOffers(),
        widget.deps.applicationService.listApplications(),
      ]);
      if (!mounted) return;
      final applications = results[1] as List<DeveloperApplication>;
      setState(() {
        _offers = results[0] as List<DeveloperOffer>;
        _appliedOfferIds =
            applications.map((application) => application.jobOfferId).toSet();
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Impossible de charger les offres.');
    }
  }

  void _reload() {
    setState(() {
      _offers = [];
      _appliedOfferIds = {};
      _error = null;
      _load = _loadOffers();
    });
  }

  Future<void> _apply(DeveloperOffer offer) async {
    setState(() {
      _applyingOfferId = offer.id;
      _applyError = null;
      _successMessage = null;
    });
    try {
      await widget.deps.developerOfferService.applyToOffer(offer.id);
      if (!mounted) return;
      setState(() {
        _appliedOfferIds.add(offer.id);
        _successMessage =
            'Votre candidature pour « ${offer.title} » a été envoyée.';
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _applyError = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _applyError = 'Impossible d’envoyer votre candidature.');
      }
    } finally {
      if (mounted) setState(() => _applyingOfferId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Espace développeur'),
        actions: [
          IconButton(
            key: const Key('developer-offers-refresh'),
            tooltip: 'Actualiser',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<void>(
        future: _load,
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
                    Text('Chargement des offres...'),
                  ],
                ),
              ),
            ]);
          }
          if (_error != null) {
            return _pageList([
              _heading(),
              const SizedBox(height: 24),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_error!, style: const TextStyle(color: errorRed)),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _reload,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ]);
          }
          if (_offers.isEmpty) {
            return _pageList([
              _heading(),
              const SizedBox(height: 24),
              const AppCard(
                child: Text(
                  'Aucune offre n’est publiée pour le moment. Revenez bientôt pour découvrir de nouvelles opportunités.',
                  key: Key('developer-offers-empty'),
                  style: TextStyle(color: mutedColor),
                ),
              ),
              const SizedBox(height: 16),
              _applicationsButton(),
            ]);
          }
          return _pageList([
            _heading(),
            const SizedBox(height: 24),
            if (_successMessage != null) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _successMessage!,
                      key: const Key('developer-offer-apply-success'),
                      style: const TextStyle(color: Color(0xFF166534)),
                    ),
                    const SizedBox(height: 8),
                    _applicationsButton(),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_applyError != null) ...[
              ErrorBanner(_applyError!),
              const SizedBox(height: 12),
            ],
            for (final offer in _offers)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        offer.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        [
                          offer.organisation,
                          if (offer.ville?.isNotEmpty == true) offer.ville!,
                        ].join(' · '),
                        style: const TextStyle(color: mutedColor),
                      ),
                      if (offer.createdAt?.isNotEmpty == true) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Publiée le ${formatFrenchDate(offer.createdAt!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: mutedColor,
                          ),
                        ),
                      ],
                      if (offer.secteur?.isNotEmpty == true) ...[
                        const SizedBox(height: 4),
                        Text(
                          offer.secteur!,
                          style: const TextStyle(color: mutedColor),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(offer.description),
                      if (offer.skills.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final skill in offer.skills)
                              Chip(label: Text(skill)),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          key: Key('developer-offer-apply-${offer.id}'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                          ),
                          onPressed: _appliedOfferIds.contains(offer.id) ||
                                  _applyingOfferId != null
                              ? null
                              : () => _apply(offer),
                          icon: _applyingOfferId == offer.id
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  _appliedOfferIds.contains(offer.id)
                                      ? Icons.check
                                      : Icons.arrow_forward,
                                ),
                          label: Text(
                            _appliedOfferIds.contains(offer.id)
                                ? 'Déjà candidaté'
                                : 'Postuler',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            _applicationsButton(),
          ]);
        },
      ),
    );
  }

  Widget _pageList(List<Widget> children) => ListView(
        key: const Key('developer-offers-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: children,
      );

  Widget _heading() => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Offres d’emploi',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: inkColor,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Parcourez les offres publiées par les organisations et postulez en quelques clics.',
            style: TextStyle(color: mutedColor),
          ),
        ],
      );

  Widget _applicationsButton() => OutlinedButton.icon(
        key: const Key('developer-offers-applications'),
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => DeveloperApplicationsScreen(deps: widget.deps),
          ),
        ),
        icon: const Icon(Icons.arrow_forward),
        label: const Text('Suivre mes candidatures'),
      );
}
