import 'package:flutter/material.dart';

import '../auth/auth_models.dart';
import '../core/validators.dart';
import '../theme.dart';
import 'brand_widgets.dart';

/// Page d'authentification, même présentation que sur le site web :
/// logo, trois icônes décoratives, puis une carte blanche avec le formulaire.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.header,
    this.icon,
    this.pushed = false,
  });

  final String title;
  final String subtitle;
  final Widget child;

  /// Contenu affiché tout en haut de la carte (ex. sélecteur de rôle).
  final Widget? header;

  /// Pastille d'icône affichée au-dessus du titre (facultative).
  final IconData? icon;

  /// Vrai pour un écran ouvert par-dessus un autre (affiche le bouton retour).
  final bool pushed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 448),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: BrandLogo()),
                        const SizedBox(height: 20),
                        const _DecorationIcons(),
                        const SizedBox(height: 24),
                        AppCard(
                          glow: true,
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (header != null) ...[
                                header!,
                                const SizedBox(height: 24),
                              ],
                              if (icon != null) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: IconBadge(icon!),
                                ),
                                const SizedBox(height: 20),
                              ],
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  height: 1.2,
                                  color: inkColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                    fontSize: 16, color: mutedColor),
                              ),
                              const SizedBox(height: 28),
                              child,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (pushed)
                const Positioned(
                  top: 0,
                  left: 0,
                  child: BackButton(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthRoleSelector extends StatelessWidget {
  const AuthRoleSelector({
    super.key,
    required this.role,
    required this.enabled,
    required this.onChanged,
    this.isSignup = false,
  });

  final UserRole role;
  final bool enabled;
  final ValueChanged<UserRole> onChanged;
  final bool isSignup;

  @override
  Widget build(BuildContext context) {
    final isOrganisation = role == UserRole.organisation;
    final prefix = isSignup ? 'signup' : 'login';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          isSignup ? 'S’inscrire en tant que' : 'Se connecter en tant que',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: inkColor,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: canvasColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: lineColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: _AuthRoleTab(
                  key: Key('$prefix-role-developer'),
                  label: 'Développeur',
                  selected: !isOrganisation,
                  enabled: enabled,
                  onTap: () => onChanged(UserRole.developpeur),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: _AuthRoleTab(
                  key: Key('$prefix-role-organisation'),
                  label: 'Organisation',
                  selected: isOrganisation,
                  enabled: enabled,
                  onTap: () => onChanged(UserRole.organisation),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthRoleTab extends StatelessWidget {
  const _AuthRoleTab({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected ? brandColor : mutedColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DecorationIcons extends StatelessWidget {
  const _DecorationIcons();

  @override
  Widget build(BuildContext context) {
    const icons = [Icons.code, Icons.work_outline, Icons.trending_up];
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final icon in icons)
          Container(
            width: 42,
            height: 42,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              color: const Color(0xD6FFFFFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0x240A66C2)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x170A66C2),
                    blurRadius: 20,
                    offset: Offset(0, 8)),
              ],
            ),
            child: Icon(icon, color: brandColor, size: 20),
          ),
      ],
    );
  }
}

/// Étiquette au-dessus du champ (comme les `<label>` du site web).
class FieldShell extends StatelessWidget {
  const FieldShell({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w600, color: inkColor),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

/// Champ texte avec icône, étiquette au-dessus et validation.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.hint,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.onChanged,
    this.maxLength,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final ValueChanged<String>? onChanged;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return FieldShell(
      label: label,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autocorrect: autocorrect,
        onChanged: onChanged,
        maxLength: maxLength,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
          counterText: maxLength == null ? null : '',
        ),
      ),
    );
  }
}

/// Bandeau d'erreur (erreur serveur, réseau, identifiants invalides…).
class ErrorBanner extends StatelessWidget {
  const ErrorBanner(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Text(
          message,
          style: const TextStyle(
            color: errorRed,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Écran de succès affiché après une inscription réussie.
class SuccessView extends StatelessWidget {
  const SuccessView({
    super.key,
    required this.title,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_outline,
            color: Color(0xFF16A34A), size: 56),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
              fontSize: 24, fontWeight: FontWeight.w800, color: inkColor),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: mutedColor, fontSize: 16),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('success-action'),
          onPressed: onPressed,
          child: Text(buttonLabel),
        ),
      ],
    );
  }
}

/// Champ mot de passe avec bouton afficher / masquer.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    this.label = 'Mot de passe',
    this.hint,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?) validator;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return FieldShell(
      label: widget.label,
      child: TextFormField(
        controller: widget.controller,
        obscureText: _obscure,
        validator: widget.validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        textInputAction: widget.textInputAction,
        onFieldSubmitted:
            widget.onSubmitted == null ? null : (_) => widget.onSubmitted!(),
        decoration: InputDecoration(
          hintText: widget.hint,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: _obscure
                ? 'Afficher le mot de passe'
                : 'Masquer le mot de passe',
            icon: Icon(_obscure
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      ),
    );
  }
}

/// Barre « Force du mot de passe : Faible / Moyen / Fort » (comme sur le web).
class PasswordStrengthMeter extends StatelessWidget {
  const PasswordStrengthMeter({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final password = controller.text;
        if (password.isEmpty) return const SizedBox.shrink();
        final label = Validators.passwordStrengthLabel(
            Validators.passwordScore(password));
        final double fraction;
        final Color barColor;
        final Color textColor;
        switch (label) {
          case 'Faible':
            fraction = 0.25;
            barColor = const Color(0xFFEF4444);
            textColor = const Color(0xFFDC2626);
          case 'Moyen':
            fraction = 0.5;
            barColor = const Color(0xFFF97316);
            textColor = const Color(0xFFC2410C);
          default:
            fraction = 1;
            barColor = const Color(0xFF16A34A);
            textColor = const Color(0xFF15803D);
        }
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  key: const Key('password-strength-bar'),
                  value: fraction,
                  minHeight: 6,
                  backgroundColor: const Color(0xFFE5E7EB),
                  color: barColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Force du mot de passe : $label',
                key: const Key('password-strength-label'),
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Liste déroulante avec étiquette, icône et validation.
/// Si [emptyOption] est fourni, il ajoute un choix « aucune valeur » (valeur '').
class DropdownField extends StatefulWidget {
  const DropdownField({
    super.key,
    required this.label,
    required this.icon,
    required this.items,
    required this.onChanged,
    this.hint = 'Sélectionnez',
    this.validator,
    this.emptyOption,
    this.initialValue,
    this.enabled = true,
  });

  final String label;
  final IconData icon;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String hint;
  final String? Function(String?)? validator;
  final String? emptyOption;
  final String? initialValue;
  final bool enabled;

  @override
  State<DropdownField> createState() => _DropdownFieldState();
}

class _DropdownFieldState extends State<DropdownField> {
  @override
  Widget build(BuildContext context) {
    return FieldShell(
      key: widget.key,
      label: widget.label,
      child: FormField<String>(
        initialValue: widget.initialValue,
        validator: widget.validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        builder: (state) {
          return TextFormField(
            readOnly: true,
            enabled: widget.enabled,
            controller: TextEditingController(text: state.value ?? widget.hint),
            style: TextStyle(
              color: state.value == null ? const Color(0xFF9CA3AF) : inkColor,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(widget.icon),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              errorText: state.errorText,
            ),
            onTap: widget.enabled
                ? () async {
                    final value = await showModalBottomSheet<String>(
                      context: context,
                      isScrollControlled: true,
                      builder: (sheetContext) => SafeArea(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight:
                                MediaQuery.sizeOf(sheetContext).height * 0.8,
                          ),
                          child: ListView(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            children: [
                              if (widget.emptyOption != null)
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(sheetContext, ''),
                                  child: Text(widget.emptyOption!),
                                ),
                              for (final item in widget.items)
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(sheetContext, item),
                                  child: Text(item),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (value != null) {
                      state.didChange(value);
                      widget.onChanged(value);
                    }
                  }
                : null,
          );
        },
      ),
    );
  }
}

/// Case « J'accepte les conditions » avec validation.
class TermsField extends StatelessWidget {
  const TermsField({super.key, required this.onChanged});

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(color: brandColor, fontWeight: FontWeight.w600);
    return FormField<bool>(
      initialValue: false,
      validator: (value) => value == true
          ? null
          : 'Vous devez accepter les conditions pour continuer.',
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: state.value ?? false,
              onChanged: (checked) {
                final value = checked ?? false;
                state.didChange(value);
                onChanged(value);
              },
              title: const Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 14, color: inkColor),
                  children: [
                    TextSpan(text: 'J’accepte les '),
                    TextSpan(text: 'conditions d’utilisation', style: link),
                    TextSpan(text: ' et la '),
                    TextSpan(text: 'politique de confidentialité', style: link),
                    TextSpan(text: '.'),
                  ],
                ),
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 4),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(color: errorRed, fontSize: 14),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Bouton principal (pilule bleue) avec indicateur de chargement.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
    this.loadingLabel,
  });

  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  /// Texte affiché pendant le chargement (par défaut, [label]).
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Text(loadingLabel ?? label),
              ],
            )
          : Text(label),
    );
  }
}

/// Ligne « Texte… Lien » centrée en bas des cartes (ex. « Déjà inscrit ? Connectez-vous »).
class SwitchAuthLink extends StatelessWidget {
  const SwitchAuthLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
    this.actionKey,
  });

  final String question;
  final String action;
  final VoidCallback? onPressed;
  final Key? actionKey;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: const TextStyle(fontSize: 14, color: mutedColor)),
        TextButton(
          key: actionKey,
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(action),
        ),
      ],
    );
  }
}

/// Message affiché quand le formulaire contient des erreurs.
void showFormErrorSnackBar(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
          content: Text('Veuillez corriger les champs signalés en rouge.')),
    );
}
