import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:material_ui/material_ui.dart';
import 'package:to_gether/to_gether/todo/presentations/pages/login_page.dart';

import '../../application/services/auth_application_service.dart';
import '../../application/services/user_application_service.dart';
import '../../infrastructure/repositories/firebase_user_repository.dart';

class AccountPage extends StatefulWidget {
  final UserApplicationService? userApplicationService;
  final AuthApplicationService? authApplicationService;

  const AccountPage({
    super.key,
    this.userApplicationService,
    this.authApplicationService,
  });

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final newPasswordController = TextEditingController();
  final currentPasswordController = TextEditingController();

  late final AuthApplicationService authService =
      widget.authApplicationService ??
          widget.userApplicationService?.authService ??
          AuthApplicationService(
            FirebaseUserRepository(FirebaseFirestore.instance),
          );

  late final UserApplicationService userApplicationService =
      widget.userApplicationService ??
          UserApplicationService(
            FirebaseUserRepository(FirebaseFirestore.instance),
            authService: authService,
          );

  bool isLoadingProfile = true;
  bool isSavingUsername = false;
  bool isSavingEmail = false;
  bool isSavingPassword = false;
  bool isSigningOut = false;
  bool isDeletingAccount = false;
  String currentEmail = '';
  String currentUsername = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    newPasswordController.dispose();
    currentPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _loadCurrentUser() async {
    final authUser = authService.firebaseAuth.currentUser;
    if (authUser == null) {
      if (mounted) {
        setState(() => isLoadingProfile = false);
      }
      return;
    }

    try {
      final profile =
          await userApplicationService.syncEmailWithAuth(authUser.uid);
      final refreshedAuthUser = authService.firebaseAuth.currentUser;
      if (!mounted) return;

      final resolvedEmail = refreshedAuthUser?.email ?? profile?.email ?? '';
      final resolvedUsername = profile?.username ?? '';
      setState(() {
        currentEmail = resolvedEmail;
        currentUsername = resolvedUsername;
        emailController.text = resolvedEmail;
        usernameController.text = resolvedUsername;
        isLoadingProfile = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoadingProfile = false);
      _showMessage('Profil konnte nicht geladen werden: $e');
    }
  }

  Future<void> _updateUsername() async {
    final authUser = authService.firebaseAuth.currentUser;
    if (authUser == null) {
      _showMessage('Kein angemeldetes Konto gefunden.');
      return;
    }

    final newUsername = usernameController.text.trim();
    if (newUsername.isEmpty) {
      _showMessage('Bitte einen neuen Username eingeben.');
      return;
    }

    if (newUsername.toLowerCase() == currentUsername.trim().toLowerCase()) {
      _showMessage(
        'Der neue Username ist gleich wie dein aktueller Username. Bitte wähle einen neuen Username.',
      );
      return;
    }

    setState(() => isSavingUsername = true);

    try {
      final updatedUser = await userApplicationService.updateUsername(
        userId: authUser.uid,
        newUsername: newUsername,
      );

      if (!mounted) return;
      setState(() {
        currentUsername = updatedUser.username;
        usernameController.text = updatedUser.username;
      });
      _showMessage('Username wurde aktualisiert.');
    } on ArgumentError catch (e) {
      _showMessage(e.message?.toString() ?? 'Ungültiger Username.');
    } on StateError catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage('Fehler beim Ändern des Usernames: $e');
    } finally {
      if (mounted) {
        setState(() => isSavingUsername = false);
      }
    }
  }

  Future<void> _updateEmail() async {
    final authUser = authService.firebaseAuth.currentUser;
    if (authUser == null) {
      _showMessage('Kein angemeldetes Konto gefunden.');
      return;
    }

    final newEmail = emailController.text.trim();
    if (newEmail.isEmpty) {
      _showMessage('Bitte eine neue E-Mail-Adresse eingeben.');
      return;
    }

    if (newEmail.toLowerCase() == currentEmail.trim().toLowerCase()) {
      _showMessage(
        'Die neue E-Mail-Adresse ist gleich wie deine aktuelle E-Mail-Adresse.',
      );
      return;
    }

    setState(() => isSavingEmail = true);

    try {
      await userApplicationService.updateEmail(
        userId: authUser.uid,
        newEmail: newEmail,
      );

      if (!mounted) return;
      _showMessage(
        'Bestätigungs-E-Mail wurde gesendet. Bitte bestätige den Link, damit die E-Mail geändert wird.',
      );
    } on ArgumentError catch (e) {
      _showMessage(e.message?.toString() ?? 'Ungültige E-Mail-Adresse.');
    } on StateError catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage('Fehler beim Ändern der E-Mail: $e');
    } finally {
      if (mounted) {
        setState(() => isSavingEmail = false);
      }
    }
  }

  Future<void> _updatePassword() async {
    final authUser = authService.firebaseAuth.currentUser;
    if (authUser == null) {
      _showMessage('Kein angemeldetes Konto gefunden.');
      return;
    }

    final currentPassword = currentPasswordController.text;
    final newPassword = newPasswordController.text;

    if (currentPassword.isEmpty || newPassword.isEmpty) {
      _showMessage('Bitte aktuelles und neues Passwort eingeben.');
      return;
    }

    if (currentPassword == newPassword) {
      _showMessage(
        'Das neue Passwort ist gleich wie dein aktuelles Passwort.',
      );
      return;
    }

    setState(() => isSavingPassword = true);

    try {
      await authService.updatePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (!mounted) return;
      currentPasswordController.clear();
      newPasswordController.clear();
      _showMessage('Passwort wurde aktualisiert.');
    } on ArgumentError catch (e) {
      _showMessage(e.message?.toString() ?? 'Ungültiges Passwort.');
    } on StateError catch (e) {
      _showMessage(e.message);
    } on fb_auth.FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'wrong-password' || 'invalid-credential' =>
          'Aktuelles Passwort ist falsch.',
        'weak-password' => 'Das neue Passwort ist zu schwach.',
        _ => 'Passwort konnte nicht geändert werden (${e.code}).',
      };
      _showMessage(msg);
    } catch (e) {
      _showMessage('Fehler beim Ändern des Passworts: $e');
    } finally {
      if (mounted) {
        setState(() => isSavingPassword = false);
      }
    }
  }

  Future<void> _signOut() async {
    setState(() => isSigningOut = true);

    try {
      await authService.signOut();
      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage('Abmelden fehlgeschlagen: $e');
    } finally {
      if (mounted) {
        setState(() => isSigningOut = false);
      }
    }
  }

  Future<void> _deleteAccount() async {
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountPasswordDialog(),
    );

    if (password == null || !mounted) return;

    setState(() => isDeletingAccount = true);

    try {
      await userApplicationService.deleteAccount(
        currentPassword: password.isEmpty ? null : password,
      );
      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } on ArgumentError catch (e) {
      _showMessage(e.message?.toString() ?? 'Ungültige Eingabe.');
    } on StateError catch (e) {
      _showMessage(e.message);
    } on fb_auth.FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'wrong-password' || 'invalid-credential' => 'Passwort ist falsch.',
        'requires-recent-login' =>
          'Bitte gib dein Passwort ein, um das Konto zu löschen.',
        'too-many-requests' =>
          'Zu viele Versuche. Bitte warte kurz und versuche es erneut.',
        _ => 'Konto konnte nicht gelöscht werden (${e.code}).',
      };
      _showMessage(msg);
    } catch (e) {
      _showMessage('Fehler beim Löschen des Kontos: $e');
    } finally {
      if (mounted) {
        setState(() => isDeletingAccount = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konto & Profil'),
      ),
      body: isLoadingProfile
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (currentEmail.isNotEmpty) ...[
                    Text(
                      'Angemeldet als: $currentEmail',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Username ändern
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Neuer Username',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: isSavingUsername ? null : _updateUsername,
                    child: Text(
                      isSavingUsername ? 'Speichert...' : 'Username speichern',
                    ),
                  ),

                  const Divider(height: 36),

                  // E-Mail ändern
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Neue E-Mail-Adresse',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: isSavingEmail ? null : _updateEmail,
                    child: Text(
                      isSavingEmail ? 'Speichert...' : 'E-Mail speichern',
                    ),
                  ),

                  const Divider(height: 36),

                  TextField(
                    controller: currentPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Aktuelles Passwort',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Passwort ändern
                  TextField(
                    controller: newPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Neues Passwort',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: isSavingPassword ? null : _updatePassword,
                    child: Text(
                      isSavingPassword ? 'Speichert...' : 'Passwort speichern',
                    ),
                  ),

                  const Divider(height: 36),

                  OutlinedButton.icon(
                    onPressed: isSigningOut ? null : _signOut,
                    icon: const Icon(Icons.logout),
                    label: Text(isSigningOut ? 'Wird abgemeldet...' : 'Abmelden'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                    onPressed: isDeletingAccount ? null : _deleteAccount,
                    icon: const Icon(Icons.delete_forever),
                    label: Text(
                      isDeletingAccount ? 'Wird gelöscht...' : 'Konto löschen',
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _DeleteAccountPasswordDialog extends StatefulWidget {
  const _DeleteAccountPasswordDialog();

  @override
  State<_DeleteAccountPasswordDialog> createState() =>
      _DeleteAccountPasswordDialogState();
}

class _DeleteAccountPasswordDialogState
    extends State<_DeleteAccountPasswordDialog> {
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Konto endgültig löschen?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Dein Profil und dein Login werden dauerhaft gelöscht.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Passwort zur Bestätigung',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _passwordController.text),
          child: const Text('Löschen'),
        ),
      ],
    );
  }
}
