import '../errors/user_validation_error.dart';

class UserValidator {
  static List<UserValidationError> validate({
    required String username,
    required String email,
    required String password,
  }) {
    final errors = <UserValidationError>[];

    // Benutzername prüfen
    final trimmedUsername = username.trim();

    if (trimmedUsername.isEmpty) {
      errors.add(UserValidationError.usernameEmpty);
    } else {
      if (trimmedUsername.length < 3) {
        errors.add(UserValidationError.usernameTooShort);
      }

      if (trimmedUsername.length > 30) {
        errors.add(UserValidationError.usernameTooLong);
      }
    }

    // E-Mail prüfen
    final trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty) {
      errors.add(UserValidationError.emailEmpty);
    } else {
      final emailPattern = RegExp(
        r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
      );

      if (!emailPattern.hasMatch(trimmedEmail)) {
        errors.add(UserValidationError.emailInvalid);
      }
    }

    // Passwort prüfen
    if (password.length < 8) {
      errors.add(UserValidationError.passwordTooShort);
    }

    return errors;
  }
}
