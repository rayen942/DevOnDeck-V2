import 'package:flutter/material.dart';

import '../app_dependencies.dart';
import '../auth/auth_models.dart';
import '../core/api_client.dart';
import '../core/validators.dart';
import '../theme.dart';
import '../widgets/form_widgets.dart';
import 'signup_developer_screen.dart';
import 'signup_organisation_screen.dart';

/// US 3 : connexion e-mail / mot de passe (développeur ou organisation).
/// Une fois la session ouverte, `DevOnDeckApp` affiche l'espace du bon rôle.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.deps,
    this.initialRole = UserRole.developpeur,
  });

  final AppDependencies deps;
  final UserRole initialRole;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late UserRole _role = widget.initialRole;
  bool _remember = true;
  bool _loading = false;
  String? _error;

  bool get _isDeveloper => _role == UserRole.developpeur;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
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
      await widget.deps.auth.login(_role, _email.text, _password.text, remember: _remember);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Connexion impossible.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openSignup() {
    final Widget screen = _isDeveloper
        ? SignupDeveloperScreen(deps: widget.deps)
        : SignupOrganisationScreen(deps: widget.deps);
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      pushed: Navigator.of(context).canPop(),
      icon: _isDeveloper ? null : Icons.business,
      title: _isDeveloper ? 'Content de vous revoir' : 'Connexion organisation',
      subtitle: _isDeveloper
          ? 'Connectez-vous à votre espace développeur.'
          : 'Accédez à l’espace de votre entreprise.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RoleTabs(
              key: const Key('login-role'),
              role: _role,
              enabled: !_loading,
              onChanged: (role) => setState(() {
                _role = role;
                _error = null;
              }),
            ),
            const SizedBox(height: 20),
            if (_error != null) ...[
              ErrorBanner(_error!),
              const SizedBox(height: 20),
            ],
            AppTextField(
              key: const Key('login-email'),
              controller: _email,
              label: _isDeveloper ? 'Adresse e-mail' : 'Adresse e-mail professionnelle',
              hint: _isDeveloper ? 'vous@exemple.com' : 'contact@entreprise.com',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              validator: Validators.email,
            ),
            const SizedBox(height: 20),
            PasswordField(
              key: const Key('login-password'),
              controller: _password,
              hint: 'Votre mot de passe',
              validator: Validators.loginPassword,
              textInputAction: TextInputAction.done,
              onSubmitted: _submit,
            ),
            const SizedBox(height: 8),
            InkWell(
              key: const Key('login-remember'),
              onTap: _loading ? null : () => setState(() => _remember = !_remember),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _remember,
                      onChanged: _loading ? null : (value) => setState(() => _remember = value ?? false),
                    ),
                    const Text('Se souvenir de moi', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SubmitButton(
              key: const Key('login-submit'),
              label: 'Se connecter',
              loadingLabel: 'Connexion…',
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: 24),
            SwitchAuthLink(
              question: _isDeveloper ? 'Pas encore de compte ?' : 'Votre organisation n’a pas encore de compte ?',
              action: 'Inscrivez-vous',
              actionKey: const Key('login-signup'),
              onPressed: _loading ? null : _openSignup,
            ),
          ],
        ),
      ),
    );
  }
}

/// Choix du type de compte (équivalent des deux pages de connexion du site web).
class _RoleTabs extends StatelessWidget {
  const _RoleTabs({
    super.key,
    required this.role,
    required this.enabled,
    required this.onChanged,
  });

  final UserRole role;
  final bool enabled;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: brandSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(child: _tab(UserRole.developpeur, 'Développeur', Icons.code)),
          Expanded(child: _tab(UserRole.organisation, 'Organisation', Icons.business)),
        ],
      ),
    );
  }

  Widget _tab(UserRole value, String label, IconData icon) {
    final selected = role == value;
    return Material(
      color: selected ? brandColor : Colors.transparent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: enabled ? () => onChanged(value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : brandColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : brandColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
