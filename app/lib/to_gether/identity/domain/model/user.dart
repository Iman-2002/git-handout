class User {
  final String id;
  final String email;
  final String username;
  final String password;

  User._({
    required this.id,
    required this.email,
    required this.username,
    required this.password,
  });

  /// Validiert Eingaben vor dem Firebase-Auth-Signup (ohne lokale ID).
  factory User.createDraft({
    required String email,
    required String username,
    required String password,
  }) {
    final normalizedEmail = _validateEmail(email);
    final trimmedUsername = _validateUsername(username);
    validatePassword(password);

    return User._(
      id: '',
      email: normalizedEmail,
      username: trimmedUsername,
      password: password,
    );
  }

  /// Erstellt den Domain-User mit der echten UID aus Firebase Auth.
  factory User.fromFirebaseAuth({
    required String uid,
    required String email,
    required String username,
    String password = '',
  }) {
    if (uid.trim().isEmpty) {
      throw ArgumentError('Firebase UID darf nicht leer sein.');
    }
    return User._(
      id: uid.trim(),
      email: _validateEmail(email),
      username: _validateUsername(username),
      password: password,
    );
  }

  factory User.fromMap({
    required String id,
    required String email,
    required String username,
    String password = '',
  }) {
    return User._(
      id: id,
      email: email.trim().toLowerCase(),
      username: username.trim(),
      password: password,
    );
  }

    User copyWith({
    String? email,
    String? username,
    String? password,
  }) {
    return User._(
      id: id,
      email: email ?? this.email,
      username: username ?? this.username,
      password: password ?? this.password,
    );
  }


  User changeUsername(String newUsername) {
    final trimmed = _validateUsername(newUsername);
    if (username.trim().toLowerCase() == trimmed.toLowerCase()) {
      throw StateError(
        'Der neue Username ist gleich wie dein aktueller Username.',
      );
    }
    return copyWith(username: trimmed);
  }

  User changeEmail(String newEmail) {
    final normalized = _validateEmail(newEmail);
    if (email.trim().toLowerCase() == normalized) {
      throw StateError(
        'Die neue E-Mail-Adresse ist gleich wie deine aktuelle E-Mail-Adresse.',
      );
    }
    return copyWith(email: normalized);
  }

  static String _validateEmail(String email) {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty || !normalized.contains('@')) {
      throw ArgumentError('Bitte eine gültige E-Mail-Adresse eingeben.');
    }
    return normalized;
  }

  static String _validateUsername(String username) {
    final trimmed = username.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Username darf nicht leer sein.');
    }
    return trimmed;
  }

  static void validatePassword(String password) {
    if (password.length < 6) {
      throw ArgumentError('Das Passwort muss mindestens 6 Zeichen lang sein.');
    }
  }

  User changePassword(String newPassword) {
    validatePassword(newPassword);
    if (password.isNotEmpty && password == newPassword) {
      throw StateError(
        'Das neue Passwort ist gleich wie dein aktuelles Passwort.',
      );
    }
    return copyWith(password: newPassword);
  }

  void ensureCanBeDeleted() {
    if (id.trim().isEmpty) {
      throw StateError('Benutzer-ID fehlt für das Löschen.');
    }
  }
}
