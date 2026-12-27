import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../data/options.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'profile_shared_widgets.dart';

class ProfileLanguagesScreen extends StatefulWidget {
  const ProfileLanguagesScreen({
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
  State<ProfileLanguagesScreen> createState() => _ProfileLanguagesScreenState();
}

class _ProfileLanguagesScreenState extends State<ProfileLanguagesScreen> {
  late Future<List<String>> _languages;
  Set<String> _selected = {};
  String? _selectedLanguage;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  List<String> get _allOptions => [
        ...{...developerLanguageOptions, ..._selected}
      ];

  bool _containsLanguage(String language) => _selected.any(
        (selected) => selected.toLowerCase() == language.toLowerCase(),
      );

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
      widget.onUpdated?.call();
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

  void _addLanguage() {
    final language = _selectedLanguage;
    if (language == null || language.isEmpty) return;
    if (_selected.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 5 langages atteint.')),
      );
      return;
    }
    setState(() {
      _selected.add(language);
      _selectedLanguage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = FutureBuilder<List<String>>(
      future: _languages,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          final retry = ProfileRetryError(
            error: snapshot.error,
            onRetry: () => setState(
              () => _languages = widget.service.getLanguages(widget.profileId),
            ),
          );
          return widget.embedded ? AppCard(child: retry) : retry;
        }
        if (!_initialized) {
          _selected = snapshot.requireData.toSet();
          _initialized = true;
        }
        final availableOptions = developerLanguageOptions
            .where((language) => !_containsLanguage(language))
            .toList();
        final card = AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Langages de programmation',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${_selected.length}/5',
                    style: TextStyle(
                      color: _selected.length >= 5 ? errorRed : mutedColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Ajoutez jusqu’à 5 langages principaux.',
                style: TextStyle(color: mutedColor),
              ),
              const SizedBox(height: 16),
              if (_selected.isEmpty)
                const Text(
                  'Aucun langage ajouté pour le moment.',
                  style: TextStyle(color: mutedColor),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final language in _selected)
                      InputChip(
                        key: Key('language-$language'),
                        label: Text(language),
                        onDeleted: () => setState(
                          () => _selected.remove(language),
                        ),
                      ),
                  ],
                ),
              if (_selected.length >= 5) ...[
                const SizedBox(height: 8),
                const Text(
                  'Maximum 5 langages atteint.',
                  style: TextStyle(
                    color: errorRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: DropdownField(
                      key: ValueKey(_selectedLanguage),
                      label: 'Choisir un langage',
                      icon: Icons.code,
                      hint: 'Sélectionnez un langage',
                      items: availableOptions,
                      enabled: _selected.length < 5,
                      initialValue: _selectedLanguage,
                      onChanged: (value) =>
                          setState(() => _selectedLanguage = value),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    key: const Key('profile-language-add'),
                    onPressed:
                        _selectedLanguage == null || _selected.length >= 5
                            ? null
                            : _addLanguage,
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter'),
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
      appBar: AppBar(title: const Text('Mes langages')),
      body: body,
    );
  }
}
