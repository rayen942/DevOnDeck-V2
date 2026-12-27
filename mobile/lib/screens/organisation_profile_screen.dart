import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/api_client.dart';
import '../core/validators.dart';
import '../organisation/organisation_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class OrganisationProfileScreen extends StatefulWidget {
  const OrganisationProfileScreen({
    super.key,
    required this.service,
    this.embedded = false,
    this.onProfileLoaded,
  });

  final OrganisationProfileService service;
  final bool embedded;
  final ValueChanged<OrganisationProfile>? onProfileLoaded;

  @override
  State<OrganisationProfileScreen> createState() =>
      _OrganisationProfileScreenState();
}

class _OrganisationProfileScreenState extends State<OrganisationProfileScreen> {
  late Future<OrganisationProfile> _profile;
  final _formKey = GlobalKey<FormState>();
  TextEditingController? _raisonSociale;
  TextEditingController? _secteur;
  TextEditingController? _ville;
  TextEditingController? _siteWeb;
  bool _editing = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<OrganisationProfile> _loadProfile() async {
    final profile = await widget.service.getProfile();
    widget.onProfileLoaded?.call(profile);
    return profile;
  }

  @override
  void dispose() {
    _raisonSociale?.dispose();
    _secteur?.dispose();
    _ville?.dispose();
    _siteWeb?.dispose();
    super.dispose();
  }

  void _startEditing(OrganisationProfile profile) {
    _raisonSociale?.dispose();
    _secteur?.dispose();
    _ville?.dispose();
    _siteWeb?.dispose();
    setState(() {
      _raisonSociale = TextEditingController(text: profile.raisonSociale)
        ..addListener(_onFormChanged);
      _secteur = TextEditingController(text: profile.secteur)
        ..addListener(_onFormChanged);
      _ville = TextEditingController(text: profile.ville)
        ..addListener(_onFormChanged);
      _siteWeb = TextEditingController(text: profile.siteWeb ?? '')
        ..addListener(_onFormChanged);
      _error = null;
      _editing = true;
    });
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  void _cancelEditing() {
    setState(() {
      _editing = false;
      _error = null;
    });
  }

  Future<void> _openWebsite(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme.toLowerCase()) ||
        uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le site web n’est pas valide.')),
      );
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d’ouvrir ce site web.')),
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.message ?? 'Impossible d’ouvrir ce site web.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await widget.service.updateProfile(
        raisonSociale: _raisonSociale!.text,
        secteur: _secteur!.text,
        ville: _ville!.text,
        siteWeb: _siteWeb!.text,
      );
      if (!mounted) return;
      setState(() {
        _profile = Future.value(updated);
        _editing = false;
      });
      widget.onProfileLoaded?.call(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil organisation mis à jour.')),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<OrganisationProfile>(
      future: _profile,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return widget.embedded
              ? const AppCard(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Flexible(
                        child: Text(
                          'Chargement du profil organisation...',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                )
              : const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final error = snapshot.error;
          final errorContent = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ErrorBanner(
                error is ApiException
                    ? error.message
                    : 'Impossible de charger le profil organisation.',
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const Key('organisation-profile-retry'),
                onPressed: () => setState(() => _profile = _loadProfile()),
                child: const Text('Réessayer'),
              ),
            ],
          );
          return widget.embedded
              ? AppCard(child: errorContent)
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: errorContent,
                  ),
                );
        }
        final profile = snapshot.requireData;
        final card = AppCard(
          child: _editing ? _buildForm(profile) : _buildSummary(profile),
        );
        return widget.embedded
            ? card
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [card],
              );
      },
    );
    if (widget.embedded) return body;
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(
        title: FutureBuilder<OrganisationProfile>(
          future: _profile,
          builder: (context, snapshot) => Text(
            snapshot.data?.raisonSociale.isNotEmpty == true
                ? snapshot.data!.raisonSociale
                : 'Profil de l’organisation',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: body,
    );
  }

  Widget _buildSummary(OrganisationProfile profile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const IconBadge(Icons.business_outlined, size: 42),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.raisonSociale,
                    key: const Key('organisation-profile-name'),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Profil de l’organisation · Gérez les coordonnées associées à votre espace.',
                    style: TextStyle(color: mutedColor),
                  ),
                ],
              ),
            ),
            IconButton(
              key: const Key('organisation-profile-edit'),
              tooltip: 'Modifier le profil',
              onPressed: () => _startEditing(profile),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        const Divider(height: 28),
        _ProfileValue(label: 'Raison sociale', value: profile.raisonSociale),
        _ProfileValue(label: 'Secteur', value: profile.secteur),
        _ProfileValue(label: 'Ville', value: profile.ville),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Site web',
                style: TextStyle(fontSize: 12, color: mutedColor),
              ),
              const SizedBox(height: 3),
              if (profile.siteWeb?.isNotEmpty == true)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openWebsite(profile.siteWeb!),
                    icon: const Icon(Icons.language, size: 18),
                    label: Text(profile.siteWeb!),
                  ),
                )
              else
                const Text('Non renseigné'),
            ],
          ),
        ),
        _ProfileValue(label: 'E-mail du compte', value: profile.email),
      ],
    );
  }

  Widget _buildForm(OrganisationProfile profile) {
    final hasChanges = _raisonSociale!.text.trim() != profile.raisonSociale ||
        _secteur!.text.trim() != profile.secteur ||
        _ville!.text.trim() != profile.ville ||
        _siteWeb!.text.trim() != (profile.siteWeb ?? '');
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profil de l’organisation',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Gérez les coordonnées associées à votre espace.',
                      style: TextStyle(color: mutedColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 28),
          AppTextField(
            key: const Key('organisation-profile-name-field'),
            controller: _raisonSociale!,
            label: 'Raison sociale',
            icon: Icons.business_outlined,
            textCapitalization: TextCapitalization.words,
            maxLength: 200,
            validator: (value) => Validators.requiredText(
              value,
              requiredMessage: 'La raison sociale est obligatoire.',
              max: 200,
              tooLong: 'La raison sociale ne doit pas dépasser 200 caractères.',
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            key: const Key('organisation-profile-sector-field'),
            controller: _secteur!,
            label: 'Secteur d’activité',
            icon: Icons.category_outlined,
            textCapitalization: TextCapitalization.words,
            maxLength: 100,
            validator: (value) => Validators.requiredText(
              value,
              requiredMessage: 'Le secteur est obligatoire.',
              max: 100,
              tooLong: 'Le secteur ne peut pas dépasser 100 caractères.',
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            key: const Key('organisation-profile-city-field'),
            controller: _ville!,
            label: 'Ville',
            icon: Icons.location_on_outlined,
            textCapitalization: TextCapitalization.words,
            maxLength: 100,
            validator: (value) => Validators.requiredText(
              value,
              requiredMessage: 'La ville est obligatoire.',
              max: 100,
              tooLong: 'La ville ne peut pas dépasser 100 caractères.',
            ),
          ),
          const SizedBox(height: 16),
          AppTextField(
            key: const Key('organisation-profile-website-field'),
            controller: _siteWeb!,
            label: 'Site web (facultatif)',
            icon: Icons.language,
            hint: 'https://entreprise.com',
            keyboardType: TextInputType.url,
            autocorrect: false,
            maxLength: 255,
            validator: (value) =>
                Validators.maxLength(value, 255,
                    'Le site web ne peut pas dépasser 255 caractères.') ??
                Validators.website(value),
          ),
          const SizedBox(height: 16),
          Text('E-mail du compte : ${profile.email}'),
          if (_error != null) ...[
            const SizedBox(height: 16),
            ErrorBanner(_error!),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('organisation-profile-cancel'),
                  onPressed: _saving ? null : _cancelEditing,
                  child: const Text('Annuler'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SubmitButton(
                  key: const Key('organisation-profile-save'),
                  label: 'Enregistrer',
                  loading: _saving,
                  onPressed: hasChanges ? _save : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileValue extends StatelessWidget {
  const _ProfileValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: mutedColor)),
          const SizedBox(height: 3),
          SelectableText(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
