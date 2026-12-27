import 'dart:async';

import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../data/options.dart';
import '../developers/developer_directory_service.dart';
import '../offres/offre_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import '../widgets/match_badge.dart';
import 'offres_screen.dart';
import 'send_message_screen.dart';

class DevelopersScreen extends StatefulWidget {
  const DevelopersScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DevelopersScreen> createState() => _DevelopersScreenState();
}

class _DevelopersScreenState extends State<DevelopersScreen> {
  static const int _pageSize = 10;
  static const Duration _debounceDelay = Duration(milliseconds: 400);

  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final List<AvailableDeveloper> _developers = [];

  Timer? _debounce;
  String _appliedQuery = '';
  List<String> _selectedLanguages = [];
  List<String> _selectedFrameworks = [];
  int? _selectedOfferId;
  String _sortMode = 'match';
  List<Offre> _offers = [];
  bool _offersLoading = true;
  String? _offersError;
  int _requestGeneration = 0;

  int _nextPage = 0;
  bool _hasMore = true;
  bool _initialLoading = true;
  bool _loadingMore = false;
  String? _initialError;
  String? _loadMoreError;

  bool get _hasActiveFilters =>
      _appliedQuery.isNotEmpty ||
      _selectedLanguages.isNotEmpty ||
      _selectedFrameworks.isNotEmpty ||
      _selectedOfferId != null;

  int get _activeFilterCount =>
      _selectedLanguages.length + _selectedFrameworks.length;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadOffers();
    _loadFirstPage();
  }

  Future<void> _loadOffers() async {
    try {
      final offers = await widget.deps.offreService.listOffres();
      if (!mounted) return;
      setState(() {
        _offers = offers;
        _offersLoading = false;
        _offersError = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _offersLoading = false;
        _offersError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _offersLoading = false;
        _offersError = 'Impossible de charger vos offres.';
      });
    }
  }

  Future<void> _openOrganisationOffers() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OffresOrganisationScreen(deps: widget.deps),
      ),
    );
    if (!mounted) return;
    await _loadOffers();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadNextPage();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      final trimmed = value.trim();
      if (trimmed == _appliedQuery) return;
      _appliedQuery = trimmed;
      _loadFirstPage();
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    if (_appliedQuery.isEmpty) {
      setState(() {});
      return;
    }
    _appliedQuery = '';
    _loadFirstPage();
  }

  void _resetFilters() {
    _debounce?.cancel();
    _searchController.clear();
    _appliedQuery = '';
    _selectedLanguages = [];
    _selectedFrameworks = [];
    _selectedOfferId = null;
    _sortMode = 'match';
    _loadFirstPage();
  }

  void _onOfferChanged(int? offerId) {
    if (offerId == _selectedOfferId) return;
    _selectedOfferId = offerId;
    if (offerId != null) _sortMode = 'match';
    _loadFirstPage();
  }

  void _onSortChanged(String? sortMode) {
    if (sortMode == null || sortMode == _sortMode) return;
    _sortMode = sortMode;
    _loadFirstPage();
  }

  void _removeLanguage(String language) {
    _selectedLanguages =
        _selectedLanguages.where((item) => item != language).toList();
    _loadFirstPage();
  }

  void _removeFramework(String framework) {
    _selectedFrameworks =
        _selectedFrameworks.where((item) => item != framework).toList();
    _loadFirstPage();
  }

  Future<void> _openFiltersSheet() async {
    final result = await showModalBottomSheet<_FilterSelection>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FiltersSheet(
        initialLanguages: _selectedLanguages,
        initialFrameworks: _selectedFrameworks,
      ),
    );
    if (result == null || !mounted) return;
    _selectedLanguages = result.languages;
    _selectedFrameworks = result.frameworks;
    _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    final generation = ++_requestGeneration;
    setState(() {
      _initialLoading = true;
      _loadingMore = false;
      _initialError = null;
      _loadMoreError = null;
      _developers.clear();
      _nextPage = 0;
      _hasMore = true;
    });
    try {
      final result = await widget.deps.developerDirectoryService.listDevelopers(
        q: _appliedQuery,
        languages: _selectedLanguages,
        frameworks: _selectedFrameworks,
        offerId: _selectedOfferId,
        sort: _selectedOfferId != null ? _sortMode : null,
        page: 0,
        size: _pageSize,
      );
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _developers.addAll(result.content);
        _nextPage = result.page + 1;
        _hasMore = !result.last;
        _initialLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _initialError = error.message;
        _initialLoading = false;
      });
    } catch (_) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _initialError = 'Impossible de charger les développeurs.';
        _initialLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_initialLoading ||
        _loadingMore ||
        !_hasMore ||
        _loadMoreError != null) {
      return;
    }
    final generation = _requestGeneration;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final result = await widget.deps.developerDirectoryService.listDevelopers(
        q: _appliedQuery,
        languages: _selectedLanguages,
        frameworks: _selectedFrameworks,
        offerId: _selectedOfferId,
        sort: _selectedOfferId != null ? _sortMode : null,
        page: _nextPage,
        size: _pageSize,
      );
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _developers.addAll(result.content);
        _nextPage = result.page + 1;
        _hasMore = !result.last;
        _loadingMore = false;
      });
    } on ApiException catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _loadMoreError = error.message;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _loadMoreError = 'Impossible de charger la page suivante.';
        _loadingMore = false;
      });
    }
  }

  void _retryLoadMore() {
    setState(() => _loadMoreError = null);
    _loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Développeurs disponibles'),
        actions: [
          IconButton(
            key: const Key('developers-refresh'),
            tooltip: 'Actualiser',
            onPressed: _loadFirstPage,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('developers-search'),
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  maxLength: 100,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Rechercher (Java, React, Spring...)',
                    counterText: '',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            key: const Key('developers-search-clear'),
                            tooltip: 'Effacer la recherche',
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.close),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const Key('developers-filters-button'),
                onPressed: _openFiltersSheet,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: const Icon(Icons.tune, size: 18),
                label: Text(_activeFilterCount > 0
                    ? 'Filtres ($_activeFilterCount)'
                    : 'Filtres'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int?>(
            key: const Key('developers-offer-select'),
            initialValue: _selectedOfferId,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Comparer avec une offre',
              prefixIcon: Icon(Icons.work_outline),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('Aucune')),
              for (final offer in _offers)
                DropdownMenuItem<int?>(
                  value: offer.id,
                  child: Text(offer.title, overflow: TextOverflow.ellipsis),
                ),
              if (!_offersLoading && _offersError == null && _offers.isEmpty)
                const DropdownMenuItem<int?>(
                  key: Key('developers-no-offers-option'),
                  value: -1,
                  enabled: false,
                  child: Text('Aucune offre publiée'),
                ),
            ],
            onChanged: _offersLoading ? null : _onOfferChanged,
          ),
          if (_offersError != null) ...[
            const SizedBox(height: 4),
            Text(
              _offersError!,
              style: const TextStyle(color: errorRed, fontSize: 12),
            ),
          ],
          if (!_offersLoading && _offersError == null && _offers.isEmpty) ...[
            const SizedBox(height: 4),
            const Text(
              'Vous n’avez encore aucune offre publiée.',
              style: TextStyle(color: mutedColor, fontSize: 12),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('developers-publish-offer'),
                onPressed: _openOrganisationOffers,
                child: const Text('Publier une offre'),
              ),
            ),
          ],
          if (_selectedOfferId != null) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: const Key('developers-sort-select'),
              initialValue: _sortMode,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Trier par',
                prefixIcon: Icon(Icons.swap_vert),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'match',
                  child: Text(
                    'Meilleure correspondance',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem(
                  value: 'default',
                  child: Text('Pertinence'),
                ),
              ],
              onChanged: _onSortChanged,
            ),
          ],
          if (_selectedLanguages.isNotEmpty ||
              _selectedFrameworks.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final language in _selectedLanguages)
                  InputChip(
                    key: Key('active-lang-$language'),
                    label: Text(language),
                    backgroundColor: brandSoft,
                    labelStyle: const TextStyle(
                      color: brandColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    onDeleted: () => _removeLanguage(language),
                  ),
                for (final framework in _selectedFrameworks)
                  InputChip(
                    key: Key('active-fw-$framework'),
                    label: Text(framework),
                    backgroundColor: brandSoft,
                    labelStyle: const TextStyle(
                      color: brandColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    onDeleted: () => _removeFramework(framework),
                  ),
                TextButton.icon(
                  key: const Key('developers-reset-filters'),
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Réinitialiser'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_initialLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_initialError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorBanner(_initialError!),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('developers-retry'),
                onPressed: _loadFirstPage,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }
    if (_developers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _hasActiveFilters
                    ? 'Aucun résultat pour cette recherche.'
                    : 'Aucun développeur disponible pour le moment.',
                key: Key(_hasActiveFilters
                    ? 'developers-no-results'
                    : 'developers-empty'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: mutedColor),
              ),
              if (_hasActiveFilters) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const Key('developers-empty-reset'),
                  onPressed: _resetFilters,
                  child: const Text('Réinitialiser les filtres'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: ListView.builder(
        key: const Key('developers-list'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _developers.length +
            ((_loadingMore || _loadMoreError != null) ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == _developers.length) {
            if (_loadMoreError != null) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    ErrorBanner(_loadMoreError!),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      key: const Key('developers-load-more-retry'),
                      onPressed: _retryLoadMore,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              );
            }
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final developer = _developers[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _DeveloperCard(
              developer: developer,
              onContact: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => SendMessageScreen(
                      deps: widget.deps, developer: developer),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterSelection {
  const _FilterSelection({required this.languages, required this.frameworks});

  final List<String> languages;
  final List<String> frameworks;
}

class _FiltersSheet extends StatefulWidget {
  const _FiltersSheet({
    required this.initialLanguages,
    required this.initialFrameworks,
  });

  final List<String> initialLanguages;
  final List<String> initialFrameworks;

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late final Set<String> _languages = {...widget.initialLanguages};
  late final Set<String> _frameworks = {...widget.initialFrameworks};

  void _toggle(Set<String> set, String value, bool selected) {
    setState(() {
      if (selected) {
        set.add(value);
      } else {
        set.remove(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.9,
      minChildSize: 0.45,
      builder: (context, scrollController) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filtrer les développeurs',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    key: const Key('filters-sheet-reset'),
                    onPressed: () => setState(() {
                      _languages.clear();
                      _frameworks.clear();
                    }),
                    child: const Text('Réinitialiser'),
                  ),
                ],
              ),
              const Divider(height: 16, color: lineColor),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    const Text(
                      'Langages',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final language in developerLanguageOptions)
                          FilterChip(
                            label: Text(language),
                            selected: _languages.contains(language),
                            onSelected: (selected) =>
                                _toggle(_languages, language, selected),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Frameworks',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final framework in developerFrameworkOptions)
                          FilterChip(
                            label: Text(framework),
                            selected: _frameworks.contains(framework),
                            onSelected: (selected) =>
                                _toggle(_frameworks, framework, selected),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('filters-sheet-apply'),
                onPressed: () => Navigator.of(context).pop(
                  _FilterSelection(
                    languages: _languages.toList(),
                    frameworks: _frameworks.toList(),
                  ),
                ),
                child: const Text('Appliquer'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard({required this.developer, required this.onContact});

  final AvailableDeveloper developer;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      key: Key('developer-card-${developer.profileId}'),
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
                      developer.fullName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: inkColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      developer.title,
                      style: const TextStyle(fontSize: 14, color: mutedColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (developer.matchPercent != null) ...[
            const SizedBox(height: 10),
            MatchBadge(
              key: Key('developer-match-${developer.profileId}'),
              percent: developer.matchPercent!,
            ),
          ],
          if (developer.languages.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final language in developer.languages)
                  Chip(
                    label: Text(language),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: brandSoft,
                    side: BorderSide.none,
                    labelStyle: const TextStyle(
                      color: brandColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              key: Key('developer-contact-${developer.developerId}'),
              onPressed: onContact,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              icon: const Icon(Icons.mail_outline, size: 16),
              label: const Text('Contacter'),
            ),
          ),
        ],
      ),
    );
  }
}
