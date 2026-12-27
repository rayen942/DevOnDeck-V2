import 'package:flutter/material.dart';

import '../core/api_client.dart';
import '../core/validators.dart';
import '../profile/developer_profile_service.dart';
import '../theme.dart';
import '../widgets/brand_widgets.dart';
import '../widgets/form_widgets.dart';

class ProfilePersonalInfoScreen extends StatefulWidget {
  const ProfilePersonalInfoScreen({
    super.key,
    required this.account,
    required this.service,
  });

  final DeveloperAccount account;
  final DeveloperProfileService service;

  @override
  State<ProfilePersonalInfoScreen> createState() =>
      _ProfilePersonalInfoScreenState();
}

class _ProfilePersonalInfoScreenState extends State<ProfilePersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _prenom = TextEditingController(text: widget.account.prenom);
  late final _nom = TextEditingController(text: widget.account.nom);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final account = await widget.service.updateAccount(
        prenom: _prenom.text,
        nom: _nom.text,
      );
      if (mounted) Navigator.of(context).pop(account);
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
      appBar: AppBar(title: const Text('Informations personnelles')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    key: const Key('profile-first-name-field'),
                    controller: _prenom,
                    label: 'Prénom',
                    icon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) => Validators.personName(value, 'prénom'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    key: const Key('profile-last-name-field'),
                    controller: _nom,
                    label: 'Nom',
                    icon: Icons.person_outline,
                    textCapitalization: TextCapitalization.words,
                    validator: (value) => Validators.personName(value, 'nom'),
                  ),
                  const SizedBox(height: 16),
                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'E-mail du compte',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    child: SelectableText(widget.account.email),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    ErrorBanner(_error!),
                  ],
                  const SizedBox(height: 24),
                  SubmitButton(
                    key: const Key('profile-personal-save'),
                    label: 'Enregistrer',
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
