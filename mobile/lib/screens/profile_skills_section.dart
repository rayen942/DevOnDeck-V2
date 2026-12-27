import 'dart:async';

import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../data/options.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';
import 'profile_shared_widgets.dart';

const Map<ProfileSkillType, List<String>> _suggestionsByType = {
  ProfileSkillType.framework: developerFrameworkOptions,
  ProfileSkillType.bibliotheque: developerLibraryOptions,
};

const Map<ProfileSkillType, String> _selectPlaceholders = {
  ProfileSkillType.framework: '-- Choisir un framework --',
  ProfileSkillType.bibliotheque: '-- Choisir une bibliothèque --',
};

class ProfileSkillsScreen extends StatefulWidget {
  const ProfileSkillsScreen({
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
  State<ProfileSkillsScreen> createState() => _ProfileSkillsScreenState();
}

class _ProfileSkillsScreenState extends State<ProfileSkillsScreen> {
  final _name = TextEditingController();
  List<ProfileSkill> _loadedSkills = const [];
  bool _loading = true;
  Object? _loadError;
  ProfileSkillType _type = ProfileSkillType.framework;
  String? _selectedOption;
  String? _error;
  String? _nameError;
  bool _saving = false;
  ProfileSkill? _pendingRemoval;
  Timer? _removeTimer;

  bool get _supportsSelect => (_suggestionsByType[_type] ?? const []).isNotEmpty;

  List<String> get _availableSuggestions {
    final base = _suggestionsByType[_type];
    if (base == null || base.isEmpty) return const [];
    final existing =
        _loadedSkills.map((skill) => skill.name.toLowerCase()).toSet();
    return base
        .where((option) => !existing.contains(option.toLowerCase()))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadSkills());
  }

  @override
  void dispose() {
    _removeTimer?.cancel();
    _name.dispose();
    super.dispose();
  }

  Future<void> _loadSkills() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final skills = await widget.service.getSkills(widget.profileId);
      if (!mounted) return;
      setState(() {
        _loadedSkills = skills;
        _selectedOption = _validSelectedOption(_selectedOption, skills);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  String? _validSelectedOption(String? current, List<ProfileSkill> skills) {
    if (current == null || !_supportsSelect) return null;
    final existing = skills.map((skill) => skill.name.toLowerCase()).toSet();
    final base = _suggestionsByType[_type] ?? const [];
    final stillAvailable =
        base.contains(current) && !existing.contains(current.toLowerCase());
    return stillAvailable ? current : null;
  }

  void _onTypeChanged(ProfileSkillType? value) {
    if (value == null || value == _type) return;
    setState(() {
      _type = value;
      _selectedOption = null;
      _name.clear();
      _nameError = null;
    });
  }

  Future<void> _add() async {
    final rawName = _supportsSelect ? (_selectedOption ?? '') : _name.text;
    final cleanedName = rawName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleanedName.isEmpty) {
      setState(() {
        _nameError = _supportsSelect
            ? 'Veuillez choisir ${_type == ProfileSkillType.framework ? 'un framework' : 'une bibliothèque'}.'
            : 'Le nom de la compétence est obligatoire.';
      });
      return;
    }
    if (cleanedName.length > 100) {
      setState(() => _nameError =
          'Le nom de la compétence ne doit pas dépasser 100 caractères.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
      _nameError = null;
    });
    try {
      final created = await widget.service.addSkill(
        widget.profileId,
        name: cleanedName,
        type: _type,
      );
      if (!mounted) return;
      widget.onUpdated?.call();
      _name.clear();
      setState(() {
        _loadedSkills = [..._loadedSkills, created];
        _selectedOption = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('« ${created.name} » ajouté.')),
      );
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _requestRemove(ProfileSkill skill) {
    final previous = _pendingRemoval;
    if (previous != null) {
      _removeTimer?.cancel();
      unawaited(_executeRemove(previous));
    }
    setState(() {
      _pendingRemoval = skill;
      _error = null;
    });
    _removeTimer = Timer(const Duration(seconds: 4), () {
      unawaited(_executeRemove(skill));
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content:
              Text('« ${skill.name} » sera supprimé dans quelques secondes.'),
          duration: const Duration(seconds: 4),
          action: SnackBarAction(label: 'Annuler', onPressed: _undoRemove),
        ),
      );
  }

  void _undoRemove() {
    _removeTimer?.cancel();
    _removeTimer = null;
    setState(() => _pendingRemoval = null);
  }

  Future<void> _executeRemove(ProfileSkill skill) async {
    if (_pendingRemoval?.id == skill.id && mounted) {
      setState(() => _pendingRemoval = null);
    }
    try {
      await widget.service.removeSkill(widget.profileId, skill.id);
      if (!mounted) return;
      widget.onUpdated?.call();
      setState(() {
        _loadedSkills =
            _loadedSkills.where((item) => item.id != skill.id).toList();
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
        unawaited(_loadSkills());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableOptions = _availableSuggestions;
    final selectedOption = _validSelectedOption(_selectedOption, _loadedSkills);
    final Widget nameField = _supportsSelect
        ? KeyedSubtree(
            key: const Key('skill-name-field'),
            child: DropdownButtonFormField<String>(
              key: ValueKey(
                'skill-select-${_type.apiValue}-${selectedOption ?? ''}-${availableOptions.length}',
              ),
              initialValue: selectedOption,
              isExpanded: true,
              menuMaxHeight: 320,
              decoration: InputDecoration(
                labelText: 'Nom de la compétence',
                errorText: _nameError,
              ),
              hint: Text(
                availableOptions.isEmpty
                    ? 'Toutes les options ont déjà été ajoutées'
                    : (_selectPlaceholders[_type] ?? 'Sélectionnez'),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              items: [
                for (final option in availableOptions)
                  DropdownMenuItem(
                    value: option,
                    child: Text(
                      option,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
              ],
              onChanged: availableOptions.isEmpty || _saving
                  ? null
                  : (value) {
                      setState(() {
                        _selectedOption = value;
                        _nameError = null;
                      });
                    },
            ),
          )
        : TextField(
            key: const Key('skill-name-field'),
            controller: _name,
            maxLength: 100,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
            decoration: InputDecoration(
              labelText: 'Nom de la compétence',
              hintText: 'Ex. CI/CD, Git, Docker',
              errorText: _nameError,
            ),
          );
    final typeField = DropdownButtonFormField<ProfileSkillType>(
      key: const Key('skill-type-field'),
      initialValue: _type,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Type'),
      items: [
        for (final type in ProfileSkillType.values)
          DropdownMenuItem(
            value: type,
            child: Text(
              type.label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
      ],
      onChanged: _saving ? null : _onTypeChanged,
    );
    final addDisabled = _saving || (_supportsSelect && selectedOption == null);
    final children = <Widget>[
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Compétences',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            const Text(
              'Frameworks, bibliothèques et compétences techniques.',
              style: TextStyle(color: mutedColor),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 310) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      nameField,
                      const SizedBox(height: 12),
                      typeField,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: nameField),
                    const SizedBox(width: 12),
                    Expanded(flex: 4, child: typeField),
                  ],
                );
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
              onPressed: addDisabled ? null : _add,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      if (_loading)
        const Center(child: CircularProgressIndicator())
      else if (_loadError != null)
        ProfileRetryError(
          error: _loadError,
          onRetry: _loadSkills,
        )
      else if (_loadedSkills.isEmpty)
        const Center(
          child: Text('Aucune compétence ajoutée pour le moment.'),
        )
      else
        AppCard(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final skill in _loadedSkills)
                InputChip(
                  key: Key('skill-${skill.id}'),
                  label: Text(
                    '${skill.name} · ${skill.type.label}',
                    style: _pendingRemoval?.id == skill.id
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: mutedColor,
                          )
                        : null,
                  ),
                  onDeleted: _pendingRemoval?.id == skill.id
                      ? null
                      : () => _requestRemove(skill),
                ),
            ],
          ),
        ),
    ];
    if (widget.embedded) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return Scaffold(
      backgroundColor: canvasColor,
      appBar: AppBar(title: const Text('Mes compétences')),
      body: ListView(padding: const EdgeInsets.all(20), children: children),
    );
  }
}
