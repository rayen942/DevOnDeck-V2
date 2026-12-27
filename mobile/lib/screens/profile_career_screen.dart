import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/api_client.dart';
import '../core/validators.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class ProfileCareerScreen extends StatefulWidget {
  const ProfileCareerScreen({
    super.key,
    required this.profile,
    required this.service,
    required this.onProfileUpdated,
    this.embedded = false,
  });

  final DeveloperProfile profile;
  final DeveloperProfileService service;
  final ValueChanged<DeveloperProfile> onProfileUpdated;
  final bool embedded;

  @override
  State<ProfileCareerScreen> createState() => _ProfileCareerScreenState();
}

class _ProfileCareerScreenState extends State<ProfileCareerScreen> {
  static const _maxCvBytes = 5 * 1024 * 1024;
  final _formKey = GlobalKey<FormState>();
  late DeveloperProfile _profile = widget.profile;
  late final _github = TextEditingController(text: _profile.githubUrl ?? '');
  late final _linkedin =
      TextEditingController(text: _profile.linkedinUrl ?? '');
  late final _years =
      TextEditingController(text: _profile.experienceYears?.toString() ?? '');
  String? _error;
  String? _cvMessage;
  bool _saving = false;
  bool _cvBusy = false;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _github.addListener(_onCareerChanged);
    _linkedin.addListener(_onCareerChanged);
    _years.addListener(_onCareerChanged);
  }

  @override
  void dispose() {
    _github.removeListener(_onCareerChanged);
    _linkedin.removeListener(_onCareerChanged);
    _years.removeListener(_onCareerChanged);
    _github.dispose();
    _linkedin.dispose();
    _years.dispose();
    super.dispose();
  }

  void _onCareerChanged() {
    setState(() {});
  }

  Future<void> _saveCareer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _cvMessage = null;
    });
    try {
      final updated = await widget.service.updateProfile(
        profileId: _profile.id,
        title: _profile.title,
        city: _profile.city,
        githubUrl: _clean(_github.text),
        linkedinUrl: _clean(_linkedin.text),
        experienceYears:
            _years.text.trim().isEmpty ? null : int.parse(_years.text.trim()),
      );
      _github.text = updated.githubUrl ?? '';
      _linkedin.text = updated.linkedinUrl ?? '';
      _years.text = updated.experienceYears?.toString() ?? '';
      _setProfile(updated);
      if (widget.embedded && mounted) setState(() => _editing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour.')),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndUploadCv() async {
    setState(() {
      _error = null;
      _cvMessage = null;
    });
    try {
      final selection = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        withData: true,
      );
      if (selection == null || selection.files.isEmpty) return;
      final file = selection.files.single;
      final bytes = file.bytes;
      if (!file.name.toLowerCase().endsWith('.pdf')) {
        setState(() => _error = 'Choisissez un fichier PDF.');
        return;
      }
      if (file.size > _maxCvBytes) {
        setState(() => _error = 'Le CV ne doit pas dépasser 5 Mo.');
        return;
      }
      if (bytes == null || bytes.length < 5) {
        setState(() => _error = 'Impossible de lire le fichier sélectionné.');
        return;
      }
      setState(() => _cvBusy = true);
      final fileName = await widget.service.uploadProfileCv(
        _profile.id,
        fileName: file.name,
        bytes: bytes,
      );
      final updated = await widget.service.getProfile(_profile.id);
      _setProfile(updated);
      if (mounted) {
        setState(() => _cvMessage = '$fileName a été enregistré.');
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() => _error = error.message ??
            'Le sélecteur de fichiers a rencontré une erreur.');
      }
    } finally {
      if (mounted) setState(() => _cvBusy = false);
    }
  }

  Future<void> _downloadCv() async {
    setState(() {
      _error = null;
      _cvMessage = null;
      _cvBusy = true;
    });
    try {
      final file = await widget.service.downloadProfileCv(_profile.id);
      final path = await FilePicker.saveFile(
        fileName: file.fileName,
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        bytes: Uint8List.fromList(file.bytes),
      );
      if (path != null && mounted) {
        setState(() => _cvMessage = 'CV enregistré sur votre appareil.');
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() =>
            _error = error.message ?? 'Le fichier n’a pas pu être enregistré.');
      }
    } finally {
      if (mounted) setState(() => _cvBusy = false);
    }
  }

  Future<void> _deleteCv() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le CV ?'),
        content: const Text(
          'Cette action supprimera le CV associé à votre profil.',
        ),
        actions: [
          TextButton(
            key: const Key('profile-cv-delete-cancel'),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            key: const Key('profile-cv-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _error = null;
      _cvMessage = null;
      _cvBusy = true;
    });
    try {
      await widget.service.deleteProfileCv(_profile.id);
      final updated = await widget.service.getProfile(_profile.id);
      _setProfile(updated);
      if (mounted) setState(() => _cvMessage = 'Le CV a été supprimé.');
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _cvBusy = false);
    }
  }

  void _setProfile(DeveloperProfile profile) {
    if (!mounted) return;
    setState(() => _profile = profile);
    widget.onProfileUpdated(profile);
  }

  void _cancelEdit() {
    _github.text = _profile.githubUrl ?? '';
    _linkedin.text = _profile.linkedinUrl ?? '';
    _years.text = _profile.experienceYears?.toString() ?? '';
    setState(() {
      _editing = false;
      _error = null;
    });
  }

  bool get _hasCareerChanges =>
      _github.text.trim() != (_profile.githubUrl ?? '') ||
      _linkedin.text.trim() != (_profile.linkedinUrl ?? '') ||
      _years.text.trim() != (_profile.experienceYears?.toString() ?? '');

  Future<void> _openExternalLink(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      setState(() => _error = 'Le lien du profil n’est pas valide.');
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        setState(() => _error = 'Impossible d’ouvrir ce lien.');
      }
    } on PlatformException catch (error) {
      if (mounted) {
        setState(() => _error =
            error.message ?? 'Impossible d’ouvrir ce lien sur l’appareil.');
      }
    }
  }

  Widget _careerValue(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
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
          if (value == null || value.isEmpty)
            const Text('Non renseigné', style: TextStyle(color: mutedColor))
          else if (label == 'GitHub' || label == 'LinkedIn')
            TextButton.icon(
              onPressed: () => _openExternalLink(value),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('Ouvrir le profil'),
            )
          else
            Text(value),
        ],
      ),
    );
  }

  Widget _buildEmbedded() {
    final hasChanges = _hasCareerChanges;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Liens et expérience',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Présentez votre parcours professionnel',
                      style: TextStyle(color: mutedColor),
                    ),
                  ],
                ),
              ),
              if (!_editing)
                IconButton(
                  key: const Key('profile-career-edit'),
                  tooltip: 'Modifier',
                  onPressed: () => setState(() {
                    _error = null;
                    _editing = true;
                  }),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(_error!),
          ],
          if (_editing)
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-github-field'),
                    controller: _github,
                    label: 'Profil GitHub (facultatif)',
                    icon: Icons.code,
                    hint: 'https://github.com/votre-nom',
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    maxLength: 2048,
                    validator: (value) =>
                        Validators.socialProfileUrl(value, 'GitHub'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-linkedin-field'),
                    controller: _linkedin,
                    label: 'Profil LinkedIn (facultatif)',
                    icon: Icons.work_outline,
                    hint: 'https://www.linkedin.com/in/votre-nom',
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    maxLength: 2048,
                    validator: (value) =>
                        Validators.socialProfileUrl(value, 'LinkedIn'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-experience-field'),
                    controller: _years,
                    label: 'Années d’expérience (facultatif)',
                    icon: Icons.timelapse_outlined,
                    hint: '0 à 60',
                    keyboardType: TextInputType.number,
                    validator: Validators.experienceYears,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _saving ? null : _cancelEdit,
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SubmitButton(
                          key: const Key('profile-career-save'),
                          label: 'Enregistrer',
                          loading: _saving,
                          onPressed: hasChanges ? _saveCareer : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else ...[
            const Divider(height: 28),
            _careerValue('GitHub', _profile.githubUrl),
            _careerValue('LinkedIn', _profile.linkedinUrl),
            _careerValue(
              'Expérience',
              _profile.experienceYears == null
                  ? null
                  : '${_profile.experienceYears} ${_profile.experienceYears == 1 ? 'an' : 'ans'}',
            ),
          ],
          const Divider(height: 28),
          Row(
            children: [
              const Icon(Icons.picture_as_pdf_outlined, color: brandColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _profile.hasCv ? 'CV en PDF enregistré.' : 'Aucun CV ajouté.',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'PDF uniquement, taille maximale : 5 Mo.',
            style: TextStyle(color: mutedColor, fontSize: 12),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('profile-cv-upload'),
            onPressed: _cvBusy ? null : _pickAndUploadCv,
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(_profile.hasCv ? 'Remplacer le CV' : 'Ajouter un CV'),
          ),
          if (_profile.hasCv) ...[
            OutlinedButton.icon(
              key: const Key('profile-cv-download'),
              onPressed: _cvBusy ? null : _downloadCv,
              icon: const Icon(Icons.download_outlined),
              label: const Text('Télécharger le CV'),
            ),
            TextButton.icon(
              key: const Key('profile-cv-delete'),
              onPressed: _cvBusy ? null : _deleteCv,
              icon: const Icon(Icons.delete_outline, color: errorRed),
              label: const Text(
                'Supprimer le CV',
                style: TextStyle(color: errorRed),
              ),
            ),
          ],
          if (_cvBusy) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(),
          ],
          if (_cvMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _cvMessage!,
              key: const Key('profile-cv-status'),
              style: TextStyle(color: Colors.green.shade700),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) return _buildEmbedded();
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Liens et expérience')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Présentez votre parcours professionnel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-github-field'),
                    controller: _github,
                    label: 'Profil GitHub (facultatif)',
                    icon: Icons.code,
                    hint: 'https://github.com/votre-nom',
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    validator: (value) =>
                        Validators.socialProfileUrl(value, 'GitHub'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-linkedin-field'),
                    controller: _linkedin,
                    label: 'Profil LinkedIn (facultatif)',
                    icon: Icons.work_outline,
                    hint: 'https://www.linkedin.com/in/votre-nom',
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    validator: (value) =>
                        Validators.socialProfileUrl(value, 'LinkedIn'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-experience-field'),
                    controller: _years,
                    label: 'Années d’expérience (facultatif)',
                    icon: Icons.timelapse_outlined,
                    hint: '0 à 60',
                    keyboardType: TextInputType.number,
                    validator: Validators.experienceYears,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    ErrorBanner(_error!),
                  ],
                  const SizedBox(height: 20),
                  SubmitButton(
                    key: const Key('profile-career-save'),
                    label: 'Enregistrer les informations',
                    loading: _saving,
                    onPressed: _saveCareer,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_outlined,
                        color: brandColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'CV en PDF',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _profile.hasCv
                                ? 'Enregistré et visible par les organisations connectées.'
                                : 'Aucun CV ajouté.',
                            style: const TextStyle(color: mutedColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'PDF uniquement, taille maximale : 5 Mo.',
                  style: TextStyle(color: mutedColor, fontSize: 12),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const Key('profile-cv-upload'),
                  onPressed: _cvBusy ? null : _pickAndUploadCv,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: Text(
                      _profile.hasCv ? 'Remplacer le CV' : 'Ajouter un CV'),
                ),
                if (_profile.hasCv) ...[
                  OutlinedButton.icon(
                    key: const Key('profile-cv-download'),
                    onPressed: _cvBusy ? null : _downloadCv,
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Télécharger le CV'),
                  ),
                  TextButton.icon(
                    key: const Key('profile-cv-delete'),
                    onPressed: _cvBusy ? null : _deleteCv,
                    icon: const Icon(Icons.delete_outline, color: errorRed),
                    label: const Text(
                      'Supprimer le CV',
                      style: TextStyle(color: errorRed),
                    ),
                  ),
                ],
                if (_cvBusy) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  ErrorBanner(_error!),
                ],
                if (_cvMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _cvMessage!,
                    key: const Key('profile-cv-status'),
                    style: TextStyle(color: Colors.green.shade700),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _clean(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
