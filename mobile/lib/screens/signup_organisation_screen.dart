import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/validators.dart';
import '../data/options.dart';
import '../auth/auth_models.dart';
import '../auth/auth_routes.dart';
import '../widgets/form_widgets.dart';
import 'login_screen.dart';

/// US 2 : création d'un compte organisation depuis le téléphone.
class SignupOrganisationScreen extends StatefulWidget {
  const SignupOrganisationScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<SignupOrganisationScreen> createState() =>
      _SignupOrganisationScreenState();
}

class _SignupOrganisationScreenState extends State<SignupOrganisationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _raisonSociale = TextEditingController();
  final _siteWeb = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _secteur;
  String? _ville;
  bool _terms = false;
  bool _loading = false;
  bool _created = false;
  String? _autoLoginError;
  String? _error;

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            LoginScreen(deps: widget.deps, initialRole: UserRole.organisation),
      ),
    );
  }

  void _selectSignupRole(UserRole role) {
    if (_loading || role == UserRole.organisation) return;
    Navigator.of(context).pushReplacementNamed(AuthRoutes.signupDeveloper);
  }

  @override
  void dispose() {
    _raisonSociale.dispose();
    _siteWeb.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) {
      showFormErrorSnackBar(context);
      return;
    }
    setState(() => _loading = true);
    try {
      await widget.deps.authService.registerOrganisation(
        raisonSociale: _raisonSociale.text,
        secteur: _secteur ?? '',
        ville: _ville,
        siteWeb: _siteWeb.text,
        email: _email.text,
        password: _password.text,
        confirmation: _confirmation.text,
        terms: _terms,
      );
      try {
        await widget.deps.auth.login(
          UserRole.organisation,
          _email.text,
          _password.text,
          remember: false,
        );
      } catch (error) {
        if (mounted) {
          setState(() {
            _created = true;
            _autoLoginError = error is ApiException
                ? error.message
                : 'Impossible de vous connecter automatiquement.';
          });
        }
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Impossible de créer le compte organisation.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_created) {
      return AuthScaffold(
        pushed: true,
        title: 'Compte créé',
        subtitle: 'Bienvenue sur DevOnDeck !',
        child: SuccessView(
          title: 'Organisation créée',
          message: _autoLoginError == null
              ? 'Votre organisation a été créée, mais la connexion automatique a échoué.'
              : 'Votre organisation a été créée, mais la connexion automatique a échoué : $_autoLoginError',
          buttonLabel: 'Se connecter',
          onPressed: _openLogin,
        ),
      );
    }

    return AuthScaffold(
      pushed: true,
      header: AuthRoleSelector(
        role: UserRole.organisation,
        enabled: !_loading,
        isSignup: true,
        onChanged: _selectSignupRole,
      ),
      icon: Icons.business,
      title: 'Créez votre espace organisation',
      subtitle: 'Renseignez les informations essentielles.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) ...[
              ErrorBanner(_error!),
              const SizedBox(height: 20),
            ],
            AppTextField(
              key: const Key('signup-org-raison'),
              controller: _raisonSociale,
              label: 'Raison sociale',
              hint: 'Nom de l’organisation',
              icon: Icons.business,
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.requiredText(
                value,
                requiredMessage: 'La raison sociale est obligatoire.',
                max: 200,
                tooLong:
                    'La raison sociale ne peut pas dépasser 200 caractères.',
              ),
            ),
            const SizedBox(height: 20),
            DropdownField(
              key: const Key('signup-org-secteur'),
              label: 'Secteur d’activité',
              icon: Icons.category_outlined,
              hint: 'Choisir un secteur',
              items: organisationSectors,
              validator: (value) => Validators.notEmpty(
                  value, 'Le secteur d’activité est obligatoire.'),
              onChanged: (value) => _secteur = value,
            ),
            const SizedBox(height: 20),
            DropdownField(
              key: const Key('signup-org-ville'),
              label: 'Ville (facultatif)',
              icon: Icons.location_on_outlined,
              hint: 'Sélectionnez une ville',
              items: tunisianCities,
              emptyOption: 'Aucune ville sélectionnée',
              onChanged: (value) => _ville = value,
            ),
            const SizedBox(height: 20),
            AppTextField(
              key: const Key('signup-org-site'),
              controller: _siteWeb,
              label: 'Site web (facultatif)',
              hint: 'https://entreprise.com',
              icon: Icons.language,
              keyboardType: TextInputType.url,
              autocorrect: false,
              validator: Validators.website,
            ),
            const SizedBox(height: 20),
            AppTextField(
              key: const Key('signup-org-email'),
              controller: _email,
              label: 'Adresse e-mail professionnelle',
              hint: 'contact@entreprise.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              validator: Validators.email,
            ),
            const SizedBox(height: 20),
            PasswordField(
              key: const Key('signup-org-password'),
              controller: _password,
              hint: '8 caractères minimum',
              validator: Validators.newPassword,
            ),
            PasswordStrengthMeter(controller: _password),
            const SizedBox(height: 20),
            PasswordField(
              key: const Key('signup-org-confirmation'),
              controller: _confirmation,
              label: 'Confirmer le mot de passe',
              validator: (value) =>
                  Validators.passwordConfirmation(value, _password.text),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 12),
            TermsField(
              key: const Key('signup-org-terms'),
              onChanged: (value) => _terms = value,
            ),
            const SizedBox(height: 16),
            SubmitButton(
              key: const Key('signup-org-submit'),
              label: 'Créer mon compte organisation',
              loadingLabel: 'Création du compte…',
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 24),
            SwitchAuthLink(
              question: 'Déjà inscrit ?',
              action: 'Connectez-vous',
              actionKey: const Key('signup-org-login'),
              onPressed: _loading ? null : _openLogin,
            ),
          ],
        ),
      ),
    );
  }
}
