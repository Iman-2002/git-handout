import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/auth_application_service.dart';
import '../../application/services/user_application_service.dart';
import '../../infrastructure/repositories/firebase_user_repository.dart';
import 'account_page.dart';

class RegisterPage extends StatefulWidget {
  final UserApplicationService? userApplicationService;
  final AuthApplicationService? authApplicationService;

  const RegisterPage({
    super.key,
    this.userApplicationService,
    this.authApplicationService,
  });

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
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
    emailController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _register() async {
    final email = emailController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || username.isEmpty || password.isEmpty) {
      _showError('Bitte E-Mail, Username und Passwort ausfüllen.');
      return;
    }

    setState(() => isLoading = true);

    try {
      await authService.register(
        email: email,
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
    } on ArgumentError catch (e) {
      _showError(e.message?.toString() ?? 'Ungültige Eingabe.');
    } on StateError catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Fehler: $e');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrieren')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-Mail',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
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
                onPressed: isLoading ? null : _register,
                child: Text(isLoading ? 'Wird registriert...' : 'Registrieren'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
