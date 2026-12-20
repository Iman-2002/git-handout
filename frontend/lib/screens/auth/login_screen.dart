import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../home/home_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _user = TextEditingController(text: 'tim.k');
  final _pass = TextEditingController(text: 'password');

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _login() {
    // Prototype: no real authentication yet.
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - 72),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset('assets/logo.png', width: 88, height: 88, semanticLabel: 'To-gether logo'),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text('Back to-gether', textAlign: TextAlign.center, style: AppText.title.copyWith(fontSize: 32)),
                    const SizedBox(height: 6),
                    Text('Your friends are waiting.', textAlign: TextAlign.center, style: AppText.bodyMuted.copyWith(fontSize: 16)),
                    const SizedBox(height: 40),
                    LabeledField(label: 'Username', controller: _user),
                    const SizedBox(height: 16),
                    LabeledField(label: 'Password', controller: _pass, obscure: true),
                    const Spacer(),
                    const SizedBox(height: 24),
                    AppButton.primary(label: 'Log in', onPressed: _login),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('No account yet?', style: AppText.bodyMuted),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                          child: Text('Register', style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
