import 'dart:async';

import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/validators.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'profile_bio_section.dart';
import 'profile_career_screen.dart';
import 'profile_languages_section.dart';
import 'profile_shared_widgets.dart';
import 'profile_skills_section.dart';

export 'profile_bio_section.dart';
export 'profile_languages_section.dart';
export 'profile_skills_section.dart';

class DeveloperProfileScreen extends StatefulWidget {
  const DeveloperProfileScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<DeveloperProfileScreen> createState() => _DeveloperProfileScreenState();
}

class _DeveloperProfileScreenState extends State<DeveloperProfileScreen> {
  late Future<_ProfileData> _profile;
  final _personalFormKey = GlobalKey<FormState>();
  final _personalFirstName = TextEditingController();
  final _personalLastName = TextEditingController();
  final _generalFormKey = GlobalKey<FormState>();
  final _generalTitle = TextEditingController();
  final _generalCity = TextEditingController();
  bool _editingPersonal = false;
  bool _savingPersonal = false;
  String? _personalError;
  bool _editingGeneral = false;
  bool _savingGeneral = false;
  String? _generalError;

  @override
  void initState() {
    super.initState();
    _profile = _load();
  }

  @override
  void dispose() {
    _personalFirstName.dispose();
    _personalLastName.dispose();
    _generalTitle.dispose();
    _generalCity.dispose();
    super.dispose();
  }

  Future<_ProfileData> _load() async {
    final account = await widget.deps.profileService.getAccount();
    final profileId = account.profileId;
    final profile = profileId == null
        ? null
        : await widget.deps.profileService.getProfile(profileId);
    return _createProfileData(account, profile);
  }

  _ProfileData _createProfileData(
    DeveloperAccount account,
    DeveloperProfile? profile,
  ) {
    if (profile == null) {
      return _ProfileData(
        account: account,
        profile: null,
        languages: Future.value(
          const ProfileResult<List<String>>(value: []),
        ),
        skills: Future.value(
          const ProfileResult<List<ProfileSkill>>(value: []),
        ),
        bio: Future.value(const ProfileResult<String>(value: '')),
        completion: Future.value(0),
      );
    }
    final service = widget.deps.profileService;
    final languages = captureProfileRequest(service.getLanguages(profile.id));
    final skills = captureProfileRequest(service.getSkills(profile.id));
    final bio = captureProfileRequest(service.getBio(profile.id));
    final completion = Future.wait<dynamic>([languages, skills, bio]).then(
      (details) {
        final languageResult = details[0] as ProfileResult<List<String>>;
        final skillResult = details[1] as ProfileResult<List<ProfileSkill>>;
        final bioResult = details[2] as ProfileResult<String>;
        if (languageResult.error != null ||
            skillResult.error != null ||
            bioResult.error != null) {
          return null;
        }
        final languageCount = languageResult.value!.length;
        final skillCount = skillResult.value!.length;
        final hasBio = bioResult.value!.trim().isNotEmpty;
        var completed = 0;
        if (account.prenom.trim().isNotEmpty && account.nom.trim().isNotEmpty) {
          completed++;
        }
        if (profile.title.trim().isNotEmpty) completed++;
        if (profile.city?.trim().isNotEmpty == true) completed++;
        if (languageCount > 0) completed++;
        if (skillCount > 0) completed++;
        if (hasBio) completed++;
        if (profile.githubUrl?.trim().isNotEmpty == true) completed++;
        if (profile.linkedinUrl?.trim().isNotEmpty == true) completed++;
        if (profile.experienceYears != null) completed++;
        if (profile.hasCv) completed++;
        return completed * 10;
      },
    );
    return _ProfileData(
      account: account,
      profile: profile,
      languages: languages,
      skills: skills,
      bio: bio,
      completion: completion,
    );
  }

  void _reload() {
    setState(() {
      _profile = _load();
    });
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
      _reload();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(data.profile == null
                ? 'Profil créé avec succès.'
                : 'Profil modifié avec succès.')),
      );
    }
  }

  void _openPersonalInfo(_ProfileData data) {
    _personalFirstName.text = data.account.prenom;
    _personalLastName.text = data.account.nom;
    setState(() {
      _personalError = null;
      _editingPersonal = true;
    });
  }

  bool _hasPersonalChanges(_ProfileData data) =>
      _personalFirstName.text.trim() != data.account.prenom ||
      _personalLastName.text.trim() != data.account.nom;

  Future<void> _savePersonalInfo(_ProfileData data) async {
    if (!_hasPersonalChanges(data)) return;
    if (!(_personalFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _savingPersonal = true;
      _personalError = null;
    });
    try {
      final updatedAccount = await widget.deps.profileService.updateAccount(
        prenom: _personalFirstName.text,
        nom: _personalLastName.text,
      );
      if (!mounted) return;
      setState(() {
        _editingPersonal = false;
        _profile = Future.value(
          _createProfileData(updatedAccount, data.profile),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Informations personnelles mises à jour.')),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _personalError = error.message);
    } finally {
      if (mounted) setState(() => _savingPersonal = false);
    }
  }

  void _startGeneralEdit(DeveloperProfile profile) {
    _generalTitle.text = profile.title;
    _generalCity.text = profile.city ?? '';
    setState(() {
      _generalError = null;
      _editingGeneral = true;
    });
  }

  bool _hasGeneralChanges(DeveloperProfile profile) =>
      _generalTitle.text.trim() != profile.title ||
      _generalCity.text.trim() != (profile.city ?? '');

  Future<void> _saveGeneralInfo(_ProfileData data) async {
    final profile = data.profile!;
    if (!_hasGeneralChanges(profile)) return;
    if (!(_generalFormKey.currentState?.validate() ?? false)) return;
    setState(() {
      _savingGeneral = true;
      _generalError = null;
    });
    try {
      final updatedProfile = await widget.deps.profileService.updateProfile(
        profileId: profile.id,
        title: _generalTitle.text,
        city: _generalCity.text,
        githubUrl: profile.githubUrl,
        linkedinUrl: profile.linkedinUrl,
        experienceYears: profile.experienceYears,
      );
      if (!mounted) return;
      setState(() {
        _editingGeneral = false;
        _profile = Future.value(
          _createProfileData(data.account, updatedProfile),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil mis à jour.')),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _generalError = error.message);
    } finally {
      if (mounted) setState(() => _savingGeneral = false);
    }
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
              return ProfileRetryError(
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
                _identityCard(data),
                const SizedBox(height: 16),
                _personalInfoCard(data),
                const SizedBox(height: 16),
                if (profile == null)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Vous n’avez pas encore de profil développeur.',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Créez votre profil pour présenter vos compétences et votre parcours.',
                          style: TextStyle(color: mutedColor),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          key: const Key('profile-edit'),
                          onPressed: () => _openForm(data),
                          icon: const Icon(Icons.add),
                          label: const Text('Créer mon profil'),
                        ),
                      ],
                    ),
                  )
                else ...[
                  _generalInfoCard(data),
                  const SizedBox(height: 16),
                  ProfileLanguagesScreen(
                    key: const Key('profile-languages'),
                    profileId: profile.id,
                    service: widget.deps.profileService,
                    embedded: true,
                    onUpdated: _reload,
                  ),
                  const SizedBox(height: 16),
                  ProfileSkillsScreen(
                    key: const Key('profile-skills'),
                    profileId: profile.id,
                    service: widget.deps.profileService,
                    embedded: true,
                    onUpdated: _reload,
                  ),
                  const SizedBox(height: 16),
                  ProfileBioScreen(
                    key: const Key('profile-bio'),
                    profileId: profile.id,
                    service: widget.deps.profileService,
                    embedded: true,
                    onUpdated: _reload,
                  ),
                  const SizedBox(height: 16),
                  ProfileCareerScreen(
                    key: const Key('profile-career'),
                    profile: profile,
                    service: widget.deps.profileService,
                    embedded: true,
                    onProfileUpdated: (updated) {
                      if (!mounted) return;
                      setState(() {
                        _profile = Future.value(
                          _createProfileData(data.account, updated),
                        );
                      });
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _identityCard(_ProfileData data) {
    final profile = data.profile;
    final initials =
        '${data.account.prenom.trim().isNotEmpty ? data.account.prenom.trim()[0] : ''}'
                '${data.account.nom.trim().isNotEmpty ? data.account.nom.trim()[0] : ''}'
            .toUpperCase();
    final displayName = '${data.account.prenom} ${data.account.nom}'.trim();
    return AppCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: brandSoft,
            child: Text(
              initials.isEmpty ? 'DV' : initials,
              style: const TextStyle(
                color: brandColor,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayName.isEmpty ? data.account.email : displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          if (profile != null) ...[
            const SizedBox(height: 4),
            Text(
              profile.title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: mutedColor),
            ),
            if (profile.city?.trim().isNotEmpty == true)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  profile.city!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: mutedColor),
                ),
              ),
            const SizedBox(height: 20),
            FutureBuilder<int?>(
              future: data.completion,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LinearProgressIndicator();
                }
                if (snapshot.hasError || snapshot.data == null) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'La progression du profil est temporairement indisponible.',
                        style: TextStyle(color: mutedColor),
                      ),
                      TextButton(
                        onPressed: _reload,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  );
                }
                final completion = snapshot.requireData!;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Complétion du profil',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('$completion %'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: completion / 100),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _personalInfoCard(_ProfileData data) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCardHeading(
            title: 'Informations personnelles',
            subtitle: 'Votre identité et votre adresse de compte',
            icon: Icons.person_outline,
            actionLabel: 'Modifier',
            actionKey: const Key('profile-personal-edit'),
            onAction: _editingPersonal ? null : () => _openPersonalInfo(data),
          ),
          const SizedBox(height: 16),
          if (_editingPersonal)
            Form(
              key: _personalFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_personalError != null) ...[
                    ErrorBanner(_personalError!),
                    const SizedBox(height: 12),
                  ],
                  AppTextField(
                    key: const Key('profile-first-name-field'),
                    controller: _personalFirstName,
                    label: 'Prénom',
                    icon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    onChanged: (_) => setState(() {}),
                    validator: (value) =>
                        Validators.personName(value, 'prénom'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-last-name-field'),
                    controller: _personalLastName,
                    label: 'Nom',
                    icon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    onChanged: (_) => setState(() {}),
                    validator: (value) => Validators.personName(value, 'nom'),
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'E-mail du compte',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    child: SelectableText(data.account.email),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _savingPersonal
                              ? null
                              : () => setState(() => _editingPersonal = false),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SubmitButton(
                          key: const Key('profile-personal-save'),
                          label: 'Enregistrer',
                          loading: _savingPersonal,
                          onPressed: _hasPersonalChanges(data)
                              ? () => _savePersonalInfo(data)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else ...[
            ProfileValue(label: 'Prénom', value: data.account.prenom),
            const SizedBox(height: 12),
            ProfileValue(label: 'Nom', value: data.account.nom),
            const SizedBox(height: 12),
            ProfileValue(label: 'E-mail', value: data.account.email),
          ],
        ],
      ),
    );
  }

  Widget _generalInfoCard(_ProfileData data) {
    final profile = data.profile!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileCardHeading(
            title: 'Informations générales',
            subtitle: 'Votre intitulé de poste et votre localisation',
            icon: Icons.work_outline,
            actionLabel: 'Modifier',
            actionKey: const Key('profile-edit'),
            onAction: _editingGeneral ? null : () => _startGeneralEdit(profile),
          ),
          const SizedBox(height: 16),
          if (_editingGeneral)
            Form(
              key: _generalFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_generalError != null) ...[
                    ErrorBanner(_generalError!),
                    const SizedBox(height: 12),
                  ],
                  AppTextField(
                    key: const Key('profile-title-field'),
                    controller: _generalTitle,
                    label: 'Titre professionnel',
                    icon: Icons.work_outline,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 100,
                    onChanged: (_) => setState(() {}),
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
                    controller: _generalCity,
                    label: 'Ville (facultatif)',
                    icon: Icons.location_on_outlined,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    onChanged: (_) => setState(() {}),
                    validator: (value) => Validators.maxLength(
                      value,
                      100,
                      'La ville ne doit pas dépasser 100 caractères.',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _savingGeneral
                              ? null
                              : () => setState(() => _editingGeneral = false),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SubmitButton(
                          key: const Key('profile-save'),
                          label: 'Enregistrer',
                          loading: _savingGeneral,
                          onPressed: _hasGeneralChanges(profile)
                              ? () => _saveGeneralInfo(data)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else ...[
            ProfileValue(label: 'Titre professionnel', value: profile.title),
            const SizedBox(height: 12),
            ProfileValue(
              label: 'Ville',
              value: profile.city?.trim().isNotEmpty == true
                  ? profile.city!
                  : 'Non renseignée',
            ),
          ],
        ],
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
          githubUrl: widget.profile!.githubUrl,
          linkedinUrl: widget.profile!.linkedinUrl,
          experienceYears: widget.profile!.experienceYears,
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

class _ProfileData {
  const _ProfileData({
    required this.account,
    required this.profile,
    required this.languages,
    required this.skills,
    required this.bio,
    required this.completion,
  });

  final DeveloperAccount account;
  final DeveloperProfile? profile;
  final Future<ProfileResult<List<String>>> languages;
  final Future<ProfileResult<List<ProfileSkill>>> skills;
  final Future<ProfileResult<String>> bio;
  final Future<int?> completion;
}
