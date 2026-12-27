import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/validators.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class DeveloperProfileScreen extends StatefulWidget {
  const DeveloperProfileScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DeveloperProfileScreen> createState() => _DeveloperProfileScreenState();
}

class _DeveloperProfileScreenState extends State<DeveloperProfileScreen> {
  late Future<_ProfileData> _profile;

  @override
  void initState() {
    super.initState();
    _profile = _load();
  }

  Future<_ProfileData> _load() async {
    final account = await widget.deps.profileService.getAccount();
    final profileId = account.profileId;
    final profile = profileId == null
        ? null
        : await widget.deps.profileService.getProfile(profileId);
    return _ProfileData(account: account, profile: profile);
  }

  Future<void> _openForm(_ProfileData data) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => DeveloperProfileFormScreen(
          deps: widget.deps,
          userId: data.account.id,
          profile: data.profile,
        ),
      ),
    );
    if (saved == true && mounted) {
      setState(() {
        _profile = _load();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(data.profile == null
                ? 'Profil créé avec succès.'
                : 'Profil modifié avec succès.')),
      );
    }
  }

  Future<void> _openDetails(Widget screen) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Mon profil développeur')),
      body: SafeArea(
        child: FutureBuilder<_ProfileData>(
          future: _profile,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _RetryError(
                error: snapshot.error,
                onRetry: () {
                  setState(() {
                    _profile = _load();
                  });
                },
              );
            }
            final data = snapshot.requireData;
            final profile = data.profile;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        profile?.title ?? 'Votre profil n’est pas encore créé.',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      if (profile?.city != null &&
                          profile!.city!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(profile.city!,
                            style: const TextStyle(color: mutedColor)),
                      ],
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        key: const Key('profile-edit'),
                        onPressed: () => _openForm(data),
                        icon: Icon(
                            profile == null ? Icons.add : Icons.edit_outlined),
                        label: Text(profile == null
                            ? 'Créer mon profil'
                            : 'Modifier mon profil'),
                      ),
                    ],
                  ),
                ),
                if (profile != null) ...[
                  const SizedBox(height: 16),
                  _ProfileAction(
                    key: const Key('profile-languages'),
                    icon: Icons.code,
                    title: 'Langages principaux',
                    subtitle: 'Choisir jusqu’à 5 langages',
                    onTap: () => _openDetails(ProfileLanguagesScreen(
                      profileId: profile.id,
                      service: widget.deps.profileService,
                    )),
                  ),
                  _ProfileAction(
                    key: const Key('profile-skills'),
                    icon: Icons.stars_outlined,
                    title: 'Compétences, frameworks et bibliothèques',
                    subtitle: 'Ajouter ou supprimer des éléments',
                    onTap: () => _openDetails(ProfileSkillsScreen(
                      profileId: profile.id,
                      service: widget.deps.profileService,
                    )),
                  ),
                  _ProfileAction(
                    key: const Key('profile-bio'),
                    icon: Icons.person_outline,
                    title: 'Biographie',
                    subtitle: 'Présentez-vous en 500 caractères maximum',
                    onTap: () => _openDetails(ProfileBioScreen(
                      profileId: profile.id,
                      service: widget.deps.profileService,
                    )),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class DeveloperProfileFormScreen extends StatefulWidget {
  const DeveloperProfileFormScreen({
    super.key,
    required this.deps,
    required this.userId,
    this.profile,
  });

  final AppDependencies deps;
  final int userId;
  final DeveloperProfile? profile;

  @override
  State<DeveloperProfileFormScreen> createState() =>
      _DeveloperProfileFormScreenState();
}

class _DeveloperProfileFormScreenState
    extends State<DeveloperProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.profile?.title ?? '');
  late final _city = TextEditingController(text: widget.profile?.city ?? '');
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (widget.profile == null) {
        await widget.deps.profileService.createProfile(
          userId: widget.userId,
          title: _title.text,
          city: _city.text,
        );
      } else {
        await widget.deps.profileService.updateProfile(
          profileId: widget.profile!.id,
          title: _title.text,
          city: _city.text,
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
    final isEditing = widget.profile != null;
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
          title: Text(isEditing ? 'Modifier mon profil' : 'Créer mon profil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    ErrorBanner(_error!),
                    const SizedBox(height: 16),
                  ],
                  AppTextField(
                    key: const Key('profile-title-field'),
                    controller: _title,
                    label: 'Titre professionnel',
                    icon: Icons.work_outline,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => Validators.requiredText(
                      value,
                      requiredMessage:
                          'Le titre professionnel est obligatoire.',
                      max: 100,
                      tooLong:
                          'Le titre professionnel ne doit pas dépasser 100 caractères.',
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-city-field'),
                    controller: _city,
                    label: 'Ville (facultatif)',
                    icon: Icons.location_on_outlined,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) => Validators.maxLength(
                      value,
                      100,
                      'La ville ne doit pas dépasser 100 caractères.',
                    ),
                  ),
                  const SizedBox(height: 24),
                  SubmitButton(
                    key: const Key('profile-save'),
                    label: isEditing
                        ? 'Enregistrer les modifications'
                        : 'Créer mon profil',
                    loading: _saving,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileLanguagesScreen extends StatefulWidget {
  const ProfileLanguagesScreen(
      {super.key, required this.profileId, required this.service});

  final int profileId;
  final DeveloperProfileService service;

  @override
  State<ProfileLanguagesScreen> createState() => _ProfileLanguagesScreenState();
}

class _ProfileLanguagesScreenState extends State<ProfileLanguagesScreen> {
  static const _options = [
    'JavaScript',
    'TypeScript',
    'Python',
    'Java',
    'C#',
    'C++',
    'PHP',
    'Dart',
    'Kotlin',
    'Swift',
    'Go',
    'Ruby',
  ];

  late Future<List<String>> _languages;
  Set<String> _selected = {};
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  List<String> get _allOptions => [
        ...{..._options, ..._selected}
      ];

  @override
  void initState() {
    super.initState();
    _languages = widget.service.getLanguages(widget.profileId);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.updateLanguages(
        widget.profileId,
        _allOptions.where(_selected.contains).toList(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Langages enregistrés avec succès.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Mes langages')),
      body: FutureBuilder<List<String>>(
        future: _languages,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _RetryError(
              error: snapshot.error,
              onRetry: () {
                setState(() {
                  _languages = widget.service.getLanguages(widget.profileId);
                });
              },
            );
          }
          if (!_initialized) {
            _selected = snapshot.requireData.toSet();
            _initialized = true;
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                        'Sélectionnez jusqu’à 5 langages (${_selected.length}/5).'),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final language in _allOptions)
                          FilterChip(
                            label: Text(language),
                            selected: _selected.contains(language),
                            onSelected: (selected) {
                              if (selected && _selected.length >= 5) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Vous ne pouvez pas ajouter plus de 5 langages.')),
                                );
                                return;
                              }
                              setState(() {
                                if (selected) {
                                  _selected.add(language);
                                } else {
                                  _selected.remove(language);
                                }
                              });
                            },
                          ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(_error!),
                    ],
                    const SizedBox(height: 16),
                    SubmitButton(
                      key: const Key('languages-save'),
                      label: 'Enregistrer les langages',
                      loading: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ProfileSkillsScreen extends StatefulWidget {
  const ProfileSkillsScreen(
      {super.key, required this.profileId, required this.service});

  final int profileId;
  final DeveloperProfileService service;

  @override
  State<ProfileSkillsScreen> createState() => _ProfileSkillsScreenState();
}

class _ProfileSkillsScreenState extends State<ProfileSkillsScreen> {
  final _name = TextEditingController();
  late Future<List<ProfileSkill>> _skills;
  ProfileSkillType _type = ProfileSkillType.competence;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _skills = widget.service.getSkills(widget.profileId);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Le nom de la compétence est obligatoire.');
      return;
    }
    if (_name.text.trim().length > 100) {
      setState(() => _error =
          'Le nom de la compétence ne doit pas dépasser 100 caractères.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service
          .addSkill(widget.profileId, name: _name.text, type: _type);
      _name.clear();
      setState(() {
        _skills = widget.service.getSkills(widget.profileId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Compétence ajoutée avec succès.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _remove(ProfileSkill skill) async {
    setState(() => _error = null);
    try {
      await widget.service.removeSkill(widget.profileId, skill.id);
      setState(() {
        _skills = widget.service.getSkills(widget.profileId);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Compétence supprimée.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Mes compétences')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('skill-name-field'),
                  controller: _name,
                  maxLength: 100,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Nom', hintText: 'Ex. Flutter'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ProfileSkillType>(
                  key: const Key('skill-type-field'),
                  initialValue: _type,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: [
                    for (final type in ProfileSkillType.values)
                      DropdownMenuItem(value: type, child: Text(type.label)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _type = value);
                  },
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  ErrorBanner(_error!),
                ],
                const SizedBox(height: 16),
                SubmitButton(
                  key: const Key('skill-add'),
                  label: 'Ajouter',
                  loading: _saving,
                  onPressed: _add,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<List<ProfileSkill>>(
            future: _skills,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _RetryError(
                  error: snapshot.error,
                  onRetry: () {
                    setState(() {
                      _skills = widget.service.getSkills(widget.profileId);
                    });
                  },
                );
              }
              final skills = snapshot.requireData;
              if (skills.isEmpty) {
                return const Center(child: Text('Aucune compétence ajoutée.'));
              }
              return AppCard(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final skill in skills)
                      InputChip(
                        key: Key('skill-${skill.id}'),
                        label: Text('${skill.name} · ${skill.type.label}'),
                        onDeleted: () => _remove(skill),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ProfileBioScreen extends StatefulWidget {
  const ProfileBioScreen(
      {super.key, required this.profileId, required this.service});

  final int profileId;
  final DeveloperProfileService service;

  @override
  State<ProfileBioScreen> createState() => _ProfileBioScreenState();
}

class _ProfileBioScreenState extends State<ProfileBioScreen> {
  final _bio = TextEditingController();
  late Future<String> _loadedBio;
  String? _error;
  bool _saving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _loadedBio = widget.service.getBio(widget.profileId);
  }

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.service.updateBio(widget.profileId, _bio.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biographie enregistrée avec succès.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Ma biographie')),
      body: FutureBuilder<String>(
        future: _loadedBio,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _RetryError(
              error: snapshot.error,
              onRetry: () {
                setState(() {
                  _loadedBio = widget.service.getBio(widget.profileId);
                });
              },
            );
          }
          if (!_initialized) {
            _bio.text = snapshot.requireData;
            _initialized = true;
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const Key('profile-bio-field'),
                      controller: _bio,
                      maxLength: 500,
                      maxLines: 8,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Biographie',
                        hintText: 'Présentez votre parcours et vos objectifs.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      ErrorBanner(_error!),
                    ],
                    const SizedBox(height: 16),
                    SubmitButton(
                      key: const Key('bio-save'),
                      label: 'Enregistrer la biographie',
                      loading: _saving,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileData {
  const _ProfileData({required this.account, required this.profile});

  final DeveloperAccount account;
  final DeveloperProfile? profile;
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: IconBadge(icon, size: 44),
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}

class _RetryError extends StatelessWidget {
  const _RetryError({required this.error, required this.onRetry});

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
