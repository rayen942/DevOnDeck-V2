import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/validators.dart';
import '../offres/offre_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class OffresOrganisationScreen extends StatefulWidget {
  const OffresOrganisationScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<OffresOrganisationScreen> createState() =>
      _OffresOrganisationScreenState();
}

class _OffresOrganisationScreenState extends State<OffresOrganisationScreen> {
  late Future<List<Offre>> _offres;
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

  Future<void> _openForm([Offre? offre]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => OffreFormScreen(deps: widget.deps, offre: offre),
      ),
    );
    if (saved == true && mounted) {
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(offre == null
                ? 'Offre publiée avec succès.'
                : 'Offre modifiée avec succès.')),
      );
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: const Text('Mes offres'),
        actions: [
          IconButton(
            key: const Key('offers-refresh'),
            tooltip: 'Actualiser',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('offer-create'),
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Publier une offre'),
      ),
      body: FutureBuilder<List<Offre>>(
        future: _offres,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final error = snapshot.error;
            final message = error is ApiException
                ? error.message
                : 'Impossible de charger vos offres.';
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ErrorBanner(message),
                    const SizedBox(height: 12),
                    OutlinedButton(
                        onPressed: _reload, child: const Text('Réessayer')),
                  ],
                ),
              ),
            );
          }
          final offres = snapshot.requireData;
          if (offres.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Vous n’avez pas encore publié d’offre.',
                  key: Key('offers-empty'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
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
                              onPressed: () => _openForm(offre),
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
            ],
          );
        },
      ),
    );
  }
}

class OffreFormScreen extends StatefulWidget {
  const OffreFormScreen({super.key, required this.deps, this.offre});

  final AppDependencies deps;
  final Offre? offre;

  @override
  State<OffreFormScreen> createState() => _OffreFormScreenState();
}

class _OffreFormScreenState extends State<OffreFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _secteur = TextEditingController();
  final _ville = TextEditingController();
  final _skillInput = TextEditingController();
  late final List<String> _skills;
  String? _error;
  String? _skillsError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final offre = widget.offre;
    _title.text = offre?.title ?? '';
    _description.text = offre?.description ?? '';
    _secteur.text = offre?.secteur ?? '';
    _ville.text = offre?.ville ?? '';
    _skills = [...?offre?.skills];
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _secteur.dispose();
    _ville.dispose();
    _skillInput.dispose();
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
          secteur: _secteur.text,
          ville: _ville.text,
          skills: _skills,
        );
      } else {
        await widget.deps.offreService.updateOffre(
          offre.id,
          title: _title.text,
          description: _description.text,
          secteur: _secteur.text,
          ville: _ville.text,
          skills: _skills,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.offre != null;
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
          title: Text(isEditing ? 'Modifier l’offre' : 'Publier une offre')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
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
                  AppTextField(
                    controller: _secteur,
                    label: 'Secteur (facultatif)',
                    icon: Icons.category_outlined,
                    validator: (value) => Validators.maxLength(
                      value,
                      100,
                      'Le secteur ne doit pas dépasser 100 caractères.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: _ville,
                    label: 'Ville (facultatif)',
                    icon: Icons.location_on_outlined,
                    validator: (value) => Validators.maxLength(
                      value,
                      100,
                      'La ville ne doit pas dépasser 100 caractères.',
                    ),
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
                        child: TextField(
                          key: const Key('offer-skill-field'),
                          controller: _skillInput,
                          maxLength: 50,
                          textCapitalization: TextCapitalization.words,
                          onSubmitted: (_) => _addSkill(),
                          decoration: const InputDecoration(
                              hintText: 'Ex. Java, React'),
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
                            onDeleted: () =>
                                setState(() => _skills.remove(skill)),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
