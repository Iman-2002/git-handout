import '../domain/model/user.dart';
import '../domain/repositories/user_repository.dart';
import '../../identity/application/auth_application_service.dart';

class UserApplicationService {
  final UserRepository userRepository;
  final AuthApplicationService authService;

  UserApplicationService(
    this.userRepository, {
    AuthApplicationService? authService,
  }) : authService = authService ?? AuthApplicationService(userRepository);

  Future<User?> getUserById(String userId) {
    return userRepository.findById(userId);
  }

  Future<User> updateUsername({
    required String userId,
    required String newUsername,
  }) async {
    final trimmedUsername = newUsername.trim();
    final existingWithUsername =
        await userRepository.findByUsername(trimmedUsername);
    if (existingWithUsername != null && existingWithUsername.id != userId) {
      throw StateError('Dieser Username ist bereits vergeben.');
    }

    final currentUser = await userRepository.findById(userId);
    if (currentUser == null) {
      throw StateError('Benutzer wurde nicht gefunden.');
    }

    final updatedUser = currentUser.changeUsername(trimmedUsername);
    await userRepository.save(updatedUser);
    authService.updateSessionUser(updatedUser);
    return updatedUser;
  }

  Future<User> updateEmail({
    required String userId,
    required String newEmail,
  }) async {
    final normalizedEmail = newEmail.trim().toLowerCase();
    final currentUser = await userRepository.findById(userId);
    if (currentUser == null) {
      throw StateError('Benutzer wurde nicht gefunden.');
    }

    // Domain-Regeln prüfen (Format & Gleichheit mit aktueller E-Mail)
    final updatedUser = currentUser.changeEmail(normalizedEmail);

    // Prüfen, ob die E-Mail schon einem anderen Benutzer gehört
    final existingWithEmail = await userRepository.findByEmail(normalizedEmail);
    if (existingWithEmail != null && existingWithEmail.id != userId) {
      throw StateError('Diese E-Mail-Adresse ist bereits registriert.');
    }

    // Bestätigungs-E-Mail über Auth-Service senden – Firestore erst nach Bestätigung
    await authService.sendEmailChangeVerification(
      userId: userId,
      newEmail: updatedUser.email,
    );
    return currentUser;
  }

  Future<User?> syncEmailWithAuth(String userId) async {
    final profile = await userRepository.findById(userId);
    if (profile == null) {
      return null;
    }

    final authEmail = await authService.reloadAndGetCurrentEmail(userId);
    final normalizedProfileEmail = profile.email.trim().toLowerCase();
    if (authEmail != null &&
        authEmail.isNotEmpty &&
        authEmail != normalizedProfileEmail) {
      final syncedUser = profile.copyWith(email: authEmail);
      await userRepository.save(syncedUser);
      authService.updateSessionUser(syncedUser);
      return syncedUser;
    }

    return profile;
  }

  Future<void> deleteAccount({String? currentPassword}) async {
    final authUser = authService.firebaseAuth.currentUser;
    if (authUser == null) {
      throw StateError('Kein eingeloggter Benutzer gefunden.');
    }

    final user = await userRepository.findById(authUser.uid);
    if (user != null) {
      user.ensureCanBeDeleted();
    }

    // 1. Firebase-Auth-Account löschen (bei falschem Passwort bricht es hier ab)
    await authService.deleteCurrentAuthUser(currentPassword: currentPassword);

    // 2. Firestore-Dokument über UserRepository -> FirebaseUserRepository löschen
    await userRepository.deleteById(authUser.uid);
  }
}
