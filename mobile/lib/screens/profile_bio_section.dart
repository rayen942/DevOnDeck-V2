import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'profile_shared_widgets.dart';

class ProfileBioScreen extends StatefulWidget {
  const ProfileBioScreen({
    super.key,
    required this.profileId,
    required this.service,
    this.onUpdated,
    this.embedded = false,
  });

  final int profileId;
  final DeveloperProfileService service;
  final VoidCallback? onUpdated;
  final bool embedded;

  @override
  State<ProfileBioScreen> createState() => _ProfileBioScreenState();
}

class _ProfileBioScreenState extends State<ProfileBioScreen> {
  final _bio = TextEditingController();
  late Future<String> _loadedBio;
  String _originalBio = '';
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
    final draft = _bio.text;
    if (draft == _originalBio || draft.length > 500) return;
    final bio = draft.trim();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.service.updateBio(widget.profileId, bio);
      widget.onUpdated?.call();
      if (mounted) {
        setState(() {
          _originalBio = saved;
          _bio.text = saved;
        });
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
    final body = FutureBuilder<String>(
      future: _loadedBio,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final retry = ProfileRetryError(
            error: snapshot.error,
            onRetry: () => setState(
              () => _loadedBio = widget.service.getBio(widget.profileId),
            ),
          );
          return widget.embedded ? AppCard(child: retry) : retry;
        }
        if (!_initialized) {
          _originalBio = snapshot.requireData;
          _bio.text = _originalBio;
          _initialized = true;
        }
        final card = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Biographie',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              const Text(
                'Présentez votre parcours aux organisations en quelques lignes.',
                style: TextStyle(color: mutedColor),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('profile-bio-field'),
                controller: _bio,
                maxLength: 501,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Votre biographie (facultatif)',
                  hintText:
                      'Présentez votre expérience, vos motivations et vos atouts en quelques phrases...',
                  alignLabelWithHint: true,
                  counterText: '',
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_bio.text.length}/500',
                  style: TextStyle(
                    color: _bio.text.length > 500 ? errorRed : mutedColor,
                    fontWeight: _bio.text.length > 500
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
              if (_bio.text.length > 500)
                const Text(
                  'La biographie dépasse la limite de 500 caractères.',
                  key: Key('profile-bio-error'),
                  style: TextStyle(color: errorRed),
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
                onPressed: _bio.text == _originalBio || _bio.text.length > 500
                    ? null
                    : _save,
              ),
            ],
          ),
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
      appBar: AppBar(title: const Text('Ma biographie')),
      body: body,
    );
  }
}
