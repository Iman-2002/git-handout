import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/identity/domain/validators/user_validator.dart';
import 'package:to_gether/to_gether/identity/domain/errors/user_validation_error.dart';

void main() {
  group('UserValidator', () {
    test('Valid user data does not produce errors', () {
      final errors = UserValidator.validate(
        username: 'MaxMustermann',
        email: 'max@example.com',
        password: 'SicheresPasswort123',
      );

      expect(errors, isEmpty);
    });

    test('Empty username is detected', () {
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

    test('Username too short is detected', () {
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

    test('Username too long is detected', () {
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

    test('Invalid email is detected', () {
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

    test('Password too short is detected', () {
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

    test('Multiple errors are detected simultaneously', () {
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