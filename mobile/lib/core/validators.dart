import 'dart:convert';

/// Règles de validation alignées sur celles de l'API (et du site web).
/// Chaque méthode renvoie un message d'erreur, ou null si la valeur est valide.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? notEmpty(String? value, String message) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? maxLength(String? value, int max, String message) {
    if (value != null && value.trim().length > max) return message;
    return null;
  }

  /// Obligatoire, avec une longueur maximale.
  static String? requiredText(
    String? value, {
    required String requiredMessage,
    required int max,
    required String tooLong,
  }) {
    return notEmpty(value, requiredMessage) ?? maxLength(value, max, tooLong);
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'L’adresse e-mail est obligatoire.';
    final trimmed = value.trim();
    if (!_email.hasMatch(trimmed)) return 'Saisissez une adresse e-mail valide.';
    if (trimmed.length > 254) return 'L’adresse e-mail ne peut pas dépasser 254 caractères.';
    return null;
  }

  /// Mot de passe d'inscription : 8 caractères minimum, 72 octets maximum.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est obligatoire.';
    if (value.length < 8) return 'Le mot de passe doit contenir au moins 8 caractères.';
    if (utf8.encode(value).length > 72) return 'Le mot de passe ne peut pas dépasser 72 caractères.';
    return null;
  }

  /// Score de 0 à 4 (comme sur le site web) : longueur, majuscule + minuscule,
  /// chiffre, caractère spécial.
  static int passwordScore(String password) {
    var score = 0;
    if (password.length >= 8) score += 1;
    if (RegExp(r'[A-Z]').hasMatch(password) && RegExp(r'[a-z]').hasMatch(password)) score += 1;
    if (RegExp(r'\d').hasMatch(password)) score += 1;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score += 1;
    return score;
  }

  /// « Faible », « Moyen » ou « Fort ».
  static String passwordStrengthLabel(int score) {
    if (score <= 1) return 'Faible';
    if (score == 2) return 'Moyen';
    return 'Fort';
  }

  /// Mot de passe de connexion : seulement obligatoire.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est obligatoire.';
    return null;
  }

  static String? passwordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) return 'La confirmation du mot de passe est obligatoire.';
    if (value != password) return 'Les mots de passe ne correspondent pas.';
    return null;
  }

  /// Site web facultatif : http(s) uniquement.
  static String? website(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    if (trimmed.length > 255) return 'Le site web ne peut pas dépasser 255 caractères.';
    final uri = Uri.tryParse(trimmed);
    final scheme = uri?.scheme.toLowerCase();
    if (uri == null || (scheme != 'http' && scheme != 'https') || uri.host.isEmpty) {
      return 'Saisissez une adresse valide commençant par http:// ou https://.';
    }
    return null;
  }
}
