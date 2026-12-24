import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

// Pfade ggf. an deine Ordnerstruktur anpassen:
import '../../application/services/auth_application_service.dart';
import '../../application/services/user_application_service.dart';
import '../../infrastructure/repositories/firebase_user_repository.dart';
import 'account_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final UserApplicationService? userApplicationService;
  final AuthApplicationService? authApplicationService;

  const LoginPage({
    super.key,
    this.userApplicationService,
    this.authApplicationService,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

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

  bool isLoading = false;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte Username und Passwort eingeben.')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await authService.loginWithUsername(
        username: username,
        password: password,
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => AccountPage(
            userApplicationService: userApplicationService,
            authApplicationService: authService,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login fehlgeschlagen (${e.code})')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fehler: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anmelden')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Passwort',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _login,
                child: Text(isLoading ? 'Meldet an...' : 'Anmelden'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => RegisterPage(
                            userApplicationService: userApplicationService,
                          ),
                        ),
                      );
                    },
              child: const Text('Noch kein Konto? Registrieren'),
            ),
          ],
        ),
      ),
    );
  }
}
