import 'package:firebase_auth/firebase_auth.dart' as fb_auth;

import '../../identity/domain/model/user.dart';
import '../../identity/domain/repositories/user_repository.dart';

class AuthApplicationService {
  final UserRepository userRepository;
  final fb_auth.FirebaseAuth firebaseAuth;
  User? _currentSessionUser;

  AuthApplicationService(
    this.userRepository, {
    fb_auth.FirebaseAuth? firebaseAuth,
  }) : firebaseAuth = firebaseAuth ?? fb_auth.FirebaseAuth.instance;

  User? get currentSessionUser => _currentSessionUser;

  void updateSessionUser(User user) {
    if (_currentSessionUser?.id == user.id) {
      _currentSessionUser = _currentSessionUser!.copyWith(
        email: user.email,
        username: user.username,
      );
    }
  }

  Future<User> register({
    required String email,
    required String username,
    required String password,
  }) async {
    final draft = User.createDraft(
      email: email,
      username: username,
      password: password,
    );

    final existingByUsername = await userRepository.findByUsername(
      draft.username,
    );
    if (existingByUsername != null) {
      throw StateError('Dieser Username ist bereits vergeben.');
    }

    final existingByEmail = await userRepository.findByEmail(draft.email);
    if (existingByEmail != null) {
      throw StateError('Diese E-Mail-Adresse ist bereits registriert.');
    }

    final credential = await firebaseAuth.createUserWithEmailAndPassword(
      email: draft.email,
      password: draft.password,
    );

    final firebaseUser = credential.user;
    if (firebaseUser == null) {
      throw StateError('Firebase hat keinen Benutzer zurückgegeben.');
    }

    final newUser = User.fromFirebaseAuth(
      uid: firebaseUser.uid,
      email: draft.email,
      username: draft.username,
      password: draft.password,
    );

    try {
      await userRepository.save(newUser);
    } catch (_) {
      // Verwaisten Auth-Account entfernen, falls Firestore fehlschlägt
      await firebaseUser.delete();
      rethrow;
    }

    _currentSessionUser = newUser;
    return newUser;
  }

  Future<User> loginWithUsername({
    required String username,
    required String password,
  }) async {
    final user = await userRepository.findByUsername(username.trim());
    if (user == null || user.email.isEmpty) {
      throw StateError('Kein Benutzer mit diesem Username gefunden.');
    }

    await firebaseAuth.signInWithEmailAndPassword(
      email: user.email.trim().toLowerCase(),
      password: password,
    );

    final loggedInUser = user.copyWith(password: password);
    _currentSessionUser = loggedInUser;
    return loggedInUser;
  }

  Future<void> sendEmailChangeVerification({
    required String userId,
    required String newEmail,
  }) async {
    final authUser = firebaseAuth.currentUser;
    if (authUser == null || authUser.uid != userId) {
      throw StateError('Kein passender eingeloggter Benutzer gefunden.');
    }

    await authUser.verifyBeforeUpdateEmail(newEmail.trim().toLowerCase());
  }

  Future<String?> reloadAndGetCurrentEmail(String userId) async {
    final authUser = firebaseAuth.currentUser;
    if (authUser == null || authUser.uid != userId) {
      return null;
    }

    await authUser.reload();
    return firebaseAuth.currentUser?.email?.trim().toLowerCase();
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final authUser = firebaseAuth.currentUser;
    if (authUser == null) {
      throw StateError('Kein eingeloggter Benutzer gefunden.');
    }

    final email = authUser.email;
    if (email == null || email.isEmpty) {
      throw StateError('Für dieses Konto ist keine E-Mail-Adresse hinterlegt.');
    }

    if (currentPassword.isEmpty) {
      throw ArgumentError('Bitte dein aktuelles Passwort eingeben.');
    }

    User.validatePassword(newPassword);

    if (currentPassword == newPassword) {
      throw StateError(
        'Das neue Passwort ist gleich wie dein aktuelles Passwort.',
      );
    }

    final credential = fb_auth.EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await authUser.reauthenticateWithCredential(credential);
    await authUser.updatePassword(newPassword);

    if (_currentSessionUser?.id == authUser.uid) {
      _currentSessionUser = _currentSessionUser!.copyWith(
        password: newPassword,
      );
    }
  }

  Future<void> signOut() async {
    await firebaseAuth.signOut();
    _currentSessionUser = null;
  }

  Future<void> deleteCurrentAuthUser({String? currentPassword}) async {
    final authUser = firebaseAuth.currentUser;
    if (authUser == null) {
      throw StateError('Kein eingeloggter Benutzer gefunden.');
    }

    if (currentPassword != null) {
      if (currentPassword.isEmpty) {
        throw ArgumentError('Bitte dein Passwort eingeben.');
      }

      final email = authUser.email;
      if (email == null || email.isEmpty) {
        throw StateError(
          'Für dieses Konto ist keine E-Mail-Adresse hinterlegt.',
        );
      }

      final credential = fb_auth.EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await authUser.reauthenticateWithCredential(credential);
    }

    await authUser.delete();
    _currentSessionUser = null;
  }
}
