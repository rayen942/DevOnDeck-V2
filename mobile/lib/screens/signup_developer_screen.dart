import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../core/api_client.dart';
import '../core/validators.dart';
import '../data/options.dart';
import '../auth/auth_models.dart';
import '../auth/auth_routes.dart';
import '../widgets/form_widgets.dart';
import 'login_screen.dart';

/// US 1 : inscription d'un développeur depuis le téléphone.
class SignupDeveloperScreen extends StatefulWidget {
  const SignupDeveloperScreen({super.key, required this.deps});

  final AppDependencies deps;

  @override
  State<SignupDeveloperScreen> createState() => _SignupDeveloperScreenState();
}

class _SignupDeveloperScreenState extends State<SignupDeveloperScreen> {
  final _formKey = GlobalKey<FormState>();
  final _prenom = TextEditingController();
  final _nom = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  String? _title;
  String? _city;
  bool _terms = false;
  bool _loading = false;
  bool _created = false;
  String? _autoLoginError;
  String? _error;

  void _openLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            LoginScreen(deps: widget.deps, initialRole: UserRole.developpeur),
      ),
    );
  }

  void _selectSignupRole(UserRole role) {
    if (_loading || role == UserRole.developpeur) return;
    Navigator.of(context).pushReplacementNamed(AuthRoutes.signupOrganisation);
  }

  @override
  void dispose() {
    _prenom.dispose();
    _nom.dispose();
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
      await widget.deps.authService.registerDeveloper(
        prenom: _prenom.text,
        nom: _nom.text,
        title: _title ?? '',
        city: _city,
        email: _email.text,
        password: _password.text,
        terms: _terms,
      );
      try {
        await widget.deps.auth.login(
          UserRole.developpeur,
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
        return;
      }

      try {
        final account = await widget.deps.profileService.getAccount();
        if (account.profileId == null) {
          await widget.deps.profileService.createProfile(
            userId: account.id,
            title: _title ?? '',
            city: _city,
          );
        }
      } on ApiException catch (error) {
        widget.deps.pushService.messengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(
              'Votre compte est connecté, mais le profil n’a pas pu être préparé : ${error.message}',
            ),
          ),
        );
      } catch (_) {
        widget.deps.pushService.messengerKey.currentState?.showSnackBar(
          const SnackBar(
            content: Text(
              'Votre compte est connecté, mais le profil n’a pas pu être préparé.',
            ),
          ),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Impossible de créer le compte.');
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
          title: 'Inscription réussie',
          message: _autoLoginError == null
              ? 'Votre compte est prêt, mais la connexion automatique a échoué.'
              : 'Votre compte est prêt, mais la connexion automatique a échoué : $_autoLoginError',
          buttonLabel: 'Se connecter',
          onPressed: _openLogin,
        ),
      );
    }

    return AuthScaffold(
      pushed: true,
      header: AuthRoleSelector(
        role: UserRole.developpeur,
        enabled: !_loading,
        isSignup: true,
        onChanged: _selectSignupRole,
      ),
      title: 'Créez votre profil développeur',
      subtitle: 'Gratuit, en quelques minutes.',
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
              key: const Key('signup-dev-prenom'),
              controller: _prenom,
              label: 'Prénom',
              icon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.requiredText(
                value,
                requiredMessage: 'Le prénom est obligatoire.',
                max: 100,
                tooLong: 'Le prénom ne peut pas dépasser 100 caractères.',
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              key: const Key('signup-dev-nom'),
              controller: _nom,
              label: 'Nom',
              icon: Icons.person_outline,
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.requiredText(
                value,
                requiredMessage: 'Le nom est obligatoire.',
                max: 100,
                tooLong: 'Le nom ne peut pas dépasser 100 caractères.',
              ),
            ),
            const SizedBox(height: 20),
            DropdownField(
              key: const Key('signup-dev-title'),
              label: 'Titre professionnel',
              icon: Icons.work_outline,
              hint: 'Sélectionnez un titre',
              items: professionalTitles,
              validator: (value) => Validators.notEmpty(
                  value, 'Le titre professionnel est obligatoire.'),
              onChanged: (value) => _title = value,
            ),
            const SizedBox(height: 20),
            DropdownField(
              key: const Key('signup-dev-city'),
              label: 'Ville (facultatif)',
              icon: Icons.location_on_outlined,
              hint: 'Sélectionnez une ville',
              items: tunisianCities,
              emptyOption: 'Aucune ville sélectionnée',
              onChanged: (value) => _city = value,
            ),
            const SizedBox(height: 20),
            AppTextField(
              key: const Key('signup-dev-email'),
              controller: _email,
              label: 'Adresse e-mail',
              hint: 'vous@exemple.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              validator: Validators.email,
            ),
            const SizedBox(height: 20),
            PasswordField(
              key: const Key('signup-dev-password'),
              controller: _password,
              hint: '8 caractères minimum',
              validator: Validators.newPassword,
            ),
            PasswordStrengthMeter(controller: _password),
            const SizedBox(height: 20),
            PasswordField(
              key: const Key('signup-dev-confirmation'),
              controller: _confirmation,
              label: 'Confirmer le mot de passe',
              validator: (value) =>
                  Validators.passwordConfirmation(value, _password.text),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 12),
            TermsField(
              key: const Key('signup-dev-terms'),
              onChanged: (value) => _terms = value,
            ),
            const SizedBox(height: 16),
            SubmitButton(
              key: const Key('signup-dev-submit'),
              label: 'Créer mon compte',
              loadingLabel: 'Création du compte…',
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 24),
            SwitchAuthLink(
              question: 'Déjà inscrit ?',
              action: 'Connectez-vous',
              actionKey: const Key('signup-dev-login'),
              onPressed: _loading ? null : _openLogin,
            ),
          ],
        ),
      ),
    );
  }
}
