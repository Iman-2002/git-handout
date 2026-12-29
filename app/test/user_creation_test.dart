import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/identity/domain/validators/user_validator.dart';
import 'package:to_gether/to_gether/identity/domain/errors/user_validation_error.dart';

void main() {
  group('UserValidator', () {
    test('Gültige Benutzerdaten erzeugen keine Fehler', () {
      final errors = UserValidator.validate(
        username: 'MaxMustermann',
        email: 'max@example.com',
        password: 'SicheresPasswort123',
      );

      expect(errors, isEmpty);
    });

    test('Leerer Benutzername wird erkannt', () {
      final errors = UserValidator.validate(
        username: '',
        email: 'max@example.com',
        password: 'SicheresPasswort123',
      );

      expect(
        errors,
        contains(UserValidationError.usernameEmpty),
      );
    });

    test('Zu kurzer Benutzername wird erkannt', () {
      final errors = UserValidator.validate(
        username: 'Ma',
        email: 'max@example.com',
        password: 'SicheresPasswort123',
      );

      expect(
        errors,
        contains(UserValidationError.usernameTooShort),
      );
    });

    test('Zu langer Benutzername wird erkannt', () {
      final errors = UserValidator.validate(
        username: 'A' * 31,
        email: 'max@example.com',
        password: 'SicheresPasswort123',
      );

      expect(
        errors,
        contains(UserValidationError.usernameTooLong),
      );
    });

    test('Ungültige E-Mail wird erkannt', () {
      final errors = UserValidator.validate(
        username: 'MaxMustermann',
        email: 'ungueltige-email',
        password: 'SicheresPasswort123',
      );

      expect(
        errors,
        contains(UserValidationError.emailInvalid),
      );
    });

    test('Zu kurzes Passwort wird erkannt', () {
      final errors = UserValidator.validate(
        username: 'MaxMustermann',
        email: 'max@example.com',
        password: '123',
      );

      expect(
        errors,
        contains(UserValidationError.passwordTooShort),
      );
    });

    test('Mehrere Fehler werden gleichzeitig erkannt', () {
      final errors = UserValidator.validate(
        username: '',
        email: 'ungueltig',
        password: '123',
      );

      expect(
        errors,
        containsAll([
          UserValidationError.usernameEmpty,
          UserValidationError.emailInvalid,
          UserValidationError.passwordTooShort,
        ]),
      );
    });
  });
}