import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/date_formatters.dart';
import '../core/validators.dart';
import '../data/options.dart';
import '../organisation/organisation_profile_service.dart';
import '../offres/offre_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'organisation_profile_screen.dart';

class OffresOrganisationScreen extends StatefulWidget {
  const OffresOrganisationScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<OffresOrganisationScreen> createState() =>
      _OffresOrganisationScreenState();
}

class _OffresOrganisationScreenState extends State<OffresOrganisationScreen> {
  late Future<List<Offre>> _offres;
  int _organisationProfileRevision = 0;
  String _organisationName = '';
  final GlobalKey _offerFormAnchor = GlobalKey();
  Offre? _editingOffer;
  bool _isCreatingOffer = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _offres = widget.deps.offreService.listOffres();
  }

  void _reload() {
    setState(() {
      _error = null;
      _offres = widget.deps.offreService.listOffres();
    });
  }

  Future<void> _openOrganisationProfile() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OrganisationProfileScreen(
          service: widget.deps.organisationProfileService,
          onProfileLoaded: _onOrganisationProfileLoaded,
        ),
      ),
    );
    if (mounted) {
      setState(() => _organisationProfileRevision++);
    }
  }

  void _editOffer(Offre offre) {
    setState(() {
      _editingOffer = offre;
      _isCreatingOffer = false;
    });
    _scrollToOfferForm();
  }

  void _createOffer() {
    setState(() {
      _editingOffer = null;
      _isCreatingOffer = true;
    });
    _scrollToOfferForm();
  }

  void _scrollToOfferForm() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final formContext = _offerFormAnchor.currentContext;
      if (formContext != null) {
        Scrollable.ensureVisible(
          formContext,
          duration: const Duration(milliseconds: 250),
          alignment: 0.05,
        );
      }
    });
  }

  void _cancelOfferEdit() {
    setState(() {
      _editingOffer = null;
      _isCreatingOffer = false;
    });
  }

  void _handleOfferSaved() {
    final wasEditing = _editingOffer != null;
    setState(() {
      _editingOffer = null;
      _isCreatingOffer = false;
      _error = null;
      _offres = widget.deps.offreService.listOffres();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasEditing
              ? 'Offre modifiée avec succès.'
              : 'Offre publiée avec succès.',
        ),
      ),
    );
  }

  Future<void> _delete(Offre offre) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette offre ?'),
        content:
            Text('L’offre « ${offre.title} » sera supprimée définitivement.'),
        actions: [
          TextButton(
            key: const Key('offer-delete-cancel'),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('offer-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await widget.deps.offreService.deleteOffre(offre.id);
      if (!mounted) return;
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Offre supprimée avec succès.')),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  void _onOrganisationProfileLoaded(OrganisationProfile profile) {
    if (!mounted || profile.raisonSociale == _organisationName) return;
    setState(() => _organisationName = profile.raisonSociale);
  }

  Widget _pageHeading() {
    final organisationName = _organisationName.trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IconBadge(Icons.work_outline, size: 48),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                organisationName.isEmpty
                    ? 'Mes offres de postes'
                    : organisationName,
                key: const Key('organisation-offers-name-heading'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: inkColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                organisationName.isEmpty
                    ? 'Publiez vos offres et suivez vos recrutements.'
                    : 'Espace organisation · Mes offres de postes',
                style: const TextStyle(color: mutedColor),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _listContent(List<Widget> children) => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
        children: [
          _pageHeading(),
          const SizedBox(height: 20),
          _organisationProfileCard(),
          if (_isCreatingOffer || _editingOffer != null) ...[
            const SizedBox(height: 24),
            KeyedSubtree(
              key: _offerFormAnchor,
              child: OffreFormScreen(
                key: ValueKey(_editingOffer?.id ?? 'new-offer'),
                deps: widget.deps,
                offre: _editingOffer,
                embedded: true,
                onSaved: _handleOfferSaved,
                onCancel: _cancelOfferEdit,
              ),
            ),
          ],
          const SizedBox(height: 24),
          _offersHeading(),
          const SizedBox(height: 12),
          ...children,
        ],
      );

  Widget _offersHeading() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Offres publiées',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          const Text(
            'Consultez et gérez vos annonces.',
            style: TextStyle(color: mutedColor),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('offer-create'),
            onPressed: _isCreatingOffer ? null : _createOffer,
            icon: const Icon(Icons.add),
            label: const Text('Publier une offre'),
          ),
        ],
      );

  Widget _organisationProfileCard() => OrganisationProfileScreen(
        key: ValueKey(_organisationProfileRevision),
        service: widget.deps.organisationProfileService,
        embedded: true,
        onProfileLoaded: _onOrganisationProfileLoaded,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Espace organisation'),
        actions: [
          IconButton(
            key: const Key('offers-organisation-profile'),
            tooltip: 'Profil de l’organisation',
            onPressed: _openOrganisationProfile,
            icon: const Icon(Icons.business_outlined),
          ),
          IconButton(
            key: const Key('offers-refresh'),
            tooltip: 'Actualiser',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Offre>>(
        future: _offres,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _listContent([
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
                        'Chargement de vos offres...',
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
            final message = error is ApiException
                ? error.message
                : 'Impossible de charger vos offres.';
            return _listContent([
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message, style: const TextStyle(color: errorRed)),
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
          final offres = snapshot.requireData;
          if (offres.isEmpty) {
            return _listContent([
              const AppCard(
                child: Text(
                  'Vous n’avez pas encore publié d’offre.',
                  key: Key('offers-empty'),
                  style: TextStyle(color: mutedColor),
                ),
              ),
            ]);
          }
          return _listContent([
            if (_error != null) ...[
              ErrorBanner(_error!),
              const SizedBox(height: 12),
            ],
            for (final offre in offres)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        offre.title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      if (offre.createdAt != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Publiée le ${formatFrenchDate(offre.createdAt!.toIso8601String())}',
                          style: const TextStyle(color: mutedColor),
                        ),
                      ],
                      const SizedBox(height: 4),
                      if (offre.secteur?.isNotEmpty == true)
                        Chip(label: Text(offre.secteur!)),
                      if (offre.ville?.isNotEmpty == true) ...[
                        const SizedBox(height: 4),
                        Text(offre.ville!,
                            style: const TextStyle(color: mutedColor)),
                      ],
                      const SizedBox(height: 8),
                      Text(offre.description,
                          maxLines: 4, overflow: TextOverflow.ellipsis),
                      if (offre.skills.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: [
                            for (final skill in offre.skills)
                              Chip(label: Text(skill))
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: Key('offer-edit-${offre.id}'),
                            onPressed: () => _editOffer(offre),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Modifier'),
                          ),
                          TextButton.icon(
                            key: Key('offer-delete-${offre.id}'),
                            onPressed: () => _delete(offre),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ]);
        },
      ),
    );
  }
}

class OffreFormScreen extends StatefulWidget {
  const OffreFormScreen({
    super.key,
    required this.deps,
    this.offre,
    this.embedded = false,
    this.onSaved,
    this.onCancel,
  });

  final AppDependencies deps;
  final Offre? offre;
  final bool embedded;
  final VoidCallback? onSaved;
  final VoidCallback? onCancel;

  @override
  State<OffreFormScreen> createState() => _OffreFormScreenState();
}

class _OffreFormScreenState extends State<OffreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _skillInput = TextEditingController();
  final _skillFocusNode = FocusNode();
  late final List<String> _skills;
  String? _secteur;
  String? _ville;
  String? _error;
  String? _skillsError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final offre = widget.offre;
    _title.text = offre?.title ?? '';
    _description.text = offre?.description ?? '';
    _secteur = offre?.secteur;
    _ville = offre?.ville;
    _skills = [...?offre?.skills];
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _skillInput.dispose();
    _skillFocusNode.dispose();
    super.dispose();
  }

  void _addSkill() {
    final skill = _skillInput.text.trim();
    if (skill.isEmpty) return;
    if (skill.length > 50) {
      setState(() =>
          _skillsError = 'Une compétence ne doit pas dépasser 50 caractères.');
      return;
    }
    if (_skills.any((value) => value.toLowerCase() == skill.toLowerCase())) {
      setState(() => _skillsError = 'Cette compétence est déjà dans la liste.');
      return;
    }
    if (_skills.length >= 30) {
      setState(() =>
          _skillsError = 'Vous pouvez indiquer 30 compétences au maximum.');
      return;
    }
    setState(() {
      _skills.add(skill);
      _skillInput.clear();
      _skillsError = null;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_skills.isEmpty) {
      setState(
          () => _skillsError = 'Indiquez au moins une compétence recherchée.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _skillsError = null;
    });
    try {
      final offre = widget.offre;
      if (offre == null) {
        await widget.deps.offreService.createOffre(
          title: _title.text,
          description: _description.text,
          secteur: _secteur,
          ville: _ville,
          skills: _skills,
        );
      } else {
        await widget.deps.offreService.updateOffre(
          offre.id,
          title: _title.text,
          description: _description.text,
          secteur: _secteur,
          ville: _ville,
          skills: _skills,
        );
      }
      if (!mounted) return;
      if (widget.onSaved != null) {
        widget.onSaved!();
      } else {
        Navigator.of(context).pop(true);
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.offre != null;
    final form = Form(
      key: _formKey,
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              ErrorBanner(_error!),
              const SizedBox(height: 16),
            ],
            AppTextField(
              key: const Key('offer-title-field'),
              controller: _title,
              label: 'Titre du poste',
              icon: Icons.work_outline,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) => Validators.requiredText(
                value,
                requiredMessage: 'Le titre est obligatoire.',
                max: 160,
                tooLong: 'Le titre ne doit pas dépasser 160 caractères.',
              ),
            ),
            const SizedBox(height: 16),
            FieldShell(
              label: 'Description',
              child: TextFormField(
                key: const Key('offer-description-field'),
                controller: _description,
                maxLength: 5000,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => Validators.requiredText(
                  value,
                  requiredMessage: 'La description est obligatoire.',
                  max: 5000,
                  tooLong:
                      'La description ne doit pas dépasser 5000 caractères.',
                ),
                decoration: const InputDecoration(
                  hintText: 'Décrivez le poste et les missions.',
                  alignLabelWithHint: true,
                ),
              ),
            ),
            const SizedBox(height: 16),
            DropdownField(
              key: const Key('offer-sector-field'),
              initialValue: _secteur,
              items: organisationSectors,
              label: 'Secteur d’activité',
              icon: Icons.category_outlined,
              hint: 'Choisir un secteur',
              validator: (value) => Validators.notEmpty(
                value,
                'Le secteur d’activité est obligatoire.',
              ),
              onChanged: (value) => _secteur = value,
            ),
            const SizedBox(height: 16),
            DropdownField(
              key: const Key('offer-city-field'),
              initialValue: _ville,
              items: tunisianCities,
              label: 'Ville',
              icon: Icons.location_on_outlined,
              hint: 'Sélectionnez une ville',
              validator: (value) => Validators.notEmpty(
                value,
                'La ville est obligatoire.',
              ),
              onChanged: (value) => _ville = value,
            ),
            const SizedBox(height: 20),
            const Text(
              'Compétences recherchées',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: RawAutocomplete<String>(
                    textEditingController: _skillInput,
                    focusNode: _skillFocusNode,
                    optionsBuilder: (value) {
                      final query = value.text.trim().toLowerCase();
                      return offerSkillSuggestions
                          .where((skill) => skill.toLowerCase().contains(query))
                          .where((skill) => !_skills.any(
                                (selected) =>
                                    selected.toLowerCase() ==
                                    skill.toLowerCase(),
                              ));
                    },
                    onSelected: (_) => _addSkill(),
                    fieldViewBuilder: (
                      context,
                      controller,
                      focusNode,
                      onFieldSubmitted,
                    ) =>
                        TextField(
                      key: const Key('offer-skill-field'),
                      controller: controller,
                      focusNode: focusNode,
                      maxLength: 50,
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (_) {
                        onFieldSubmitted();
                        if (controller.text.trim().isNotEmpty) {
                          _addSkill();
                        }
                      },
                      decoration: const InputDecoration(
                        hintText: 'Ex. Java, React',
                      ),
                    ),
                    optionsViewBuilder: (context, onSelected, options) => Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(12),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxHeight: 240,
                            maxWidth: 320,
                          ),
                          child: ListView(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            children: [
                              for (final option in options)
                                ListTile(
                                  dense: true,
                                  title: Text(option),
                                  onTap: () => onSelected(option),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('offer-skill-add'),
                  tooltip: 'Ajouter une compétence',
                  onPressed: _addSkill,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            if (_skills.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final skill in _skills)
                    InputChip(
                      key: Key('offer-skill-${_skills.indexOf(skill)}'),
                      label: Text(skill),
                      onDeleted: () => setState(() => _skills.remove(skill)),
                    ),
                ],
              ),
            if (_skillsError != null) ...[
              const SizedBox(height: 4),
              Text(
                _skillsError!,
                style: const TextStyle(color: errorRed, fontSize: 12),
              ),
            ],
            const SizedBox(height: 20),
            SubmitButton(
              key: const Key('offer-save'),
              label: isEditing
                  ? 'Enregistrer les modifications'
                  : 'Publier l’offre',
              loading: _saving,
              onPressed: _save,
            ),
            if (widget.onCancel != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: widget.onCancel,
                child: const Text('Annuler la modification'),
              ),
            ],
          ],
        ),
      ),
    );
    if (widget.embedded) return form;

    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier l’offre' : 'Publier une offre'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: form,
        ),
      ),
    );
  }
}
