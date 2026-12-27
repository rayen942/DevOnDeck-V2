import 'package:devondeck_mobile/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('accepte une adresse valide', () {
      expect(Validators.email('ada@example.com'), isNull);
      expect(Validators.email('  ada@example.com  '), isNull);
    });

    test('refuse vide ou invalide', () {
      expect(Validators.email(''), 'L’adresse e-mail est obligatoire.');
      expect(Validators.email(null), 'L’adresse e-mail est obligatoire.');
      expect(Validators.email('ada'), 'Saisissez une adresse e-mail valide.');
      expect(Validators.email('ada@example'), 'Saisissez une adresse e-mail valide.');
    });
  });

  group('mot de passe', () {
    test('inscription : 8 caractères minimum', () {
      expect(Validators.newPassword(''), 'Le mot de passe est obligatoire.');
      expect(
        Validators.newPassword('court'),
        'Le mot de passe doit contenir au moins 8 caractères.',
      );
      expect(Validators.newPassword('Secret123!'), isNull);
    });

    test('inscription : 72 octets maximum', () {
      expect(Validators.newPassword('a' * 72), isNull);
      expect(
        Validators.newPassword('a' * 73),
        'Le mot de passe ne peut pas dépasser 72 caractères.',
      );
    });

    test('connexion : seulement obligatoire', () {
      expect(Validators.loginPassword(''), 'Le mot de passe est obligatoire.');
      expect(Validators.loginPassword('x'), isNull);
    });

    test('confirmation identique', () {
      expect(Validators.passwordConfirmation('', 'abc12345'),
          'La confirmation du mot de passe est obligatoire.');
      expect(Validators.passwordConfirmation('autre', 'abc12345'),
          'Les mots de passe ne correspondent pas.');
      expect(Validators.passwordConfirmation('abc12345', 'abc12345'), isNull);
    });
  });

  group('champs texte', () {
    test('obligatoire et longueur maximale', () {
      expect(
        Validators.requiredText('  ', requiredMessage: 'Obligatoire.', max: 5, tooLong: 'Trop long.'),
        'Obligatoire.',
      );
      expect(
        Validators.requiredText('abcdef', requiredMessage: 'Obligatoire.', max: 5, tooLong: 'Trop long.'),
        'Trop long.',
      );
      expect(
        Validators.requiredText('abc', requiredMessage: 'Obligatoire.', max: 5, tooLong: 'Trop long.'),
        isNull,
      );
    });
  });

  group('site web', () {
    test('facultatif', () {
      expect(Validators.website(''), isNull);
      expect(Validators.website(null), isNull);
    });

    test('http(s) uniquement', () {
      expect(Validators.website('https://www.entreprise.com'), isNull);
      expect(Validators.website('http://entreprise.com/page'), isNull);
      const message = 'Saisissez une adresse valide commençant par http:// ou https://.';
      expect(Validators.website('www.entreprise.com'), message);
      expect(Validators.website('ftp://entreprise.com'), message);
    });
  });

  group('force du mot de passe', () {
    test('score et libellé comme sur le site web', () {
      expect(Validators.passwordScore('abc'), 0);
      expect(Validators.passwordStrengthLabel(Validators.passwordScore('abc')), 'Faible');
      expect(Validators.passwordScore('abcdefgh'), 1);
      expect(Validators.passwordStrengthLabel(Validators.passwordScore('abcdefgh')), 'Faible');
      expect(Validators.passwordScore('Abcdefgh'), 2);
      expect(Validators.passwordStrengthLabel(Validators.passwordScore('Abcdefgh')), 'Moyen');
      expect(Validators.passwordScore('Abcdefg1'), 3);
      expect(Validators.passwordStrengthLabel(Validators.passwordScore('Abcdefg1')), 'Fort');
      expect(Validators.passwordScore('Secret123!'), 4);
    });
  });
}
