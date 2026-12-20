import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/layout.dart';
import '../home/home_shell.dart';
import '../profile/my_color_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _mail = TextEditingController(text: 'tim@uni-mail.de');
  final _user = TextEditingController(text: 'tim.k');
  final _pass = TextEditingController(text: 'password');

  @override
  void dispose() {
    _mail.dispose();
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _create() {
    context.read<AppState>().updateProfile(username: _user.text.trim(), email: _mail.text.trim());
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeShell()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return FormPage(
      title: 'Create account',
      subtitle: 'Get things done, to-gether.',
      bottom: [AppButton.primary(label: 'Start to-gether', onPressed: _create)],
      children: [
        LabeledField(label: 'Email', controller: _mail, keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 14),
        LabeledField(label: 'Username', controller: _user),
        const SizedBox(height: 14),
        LabeledField(label: 'Password', controller: _pass, obscure: true),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(child: Text('Pick your color', style: AppText.body.copyWith(fontWeight: FontWeight.w600))),
            Text(state.me.color.label, style: AppText.hint),
          ],
        ),
        const SizedBox(height: 12),
        ColorSwatchRow(
          selected: state.me.color,
          onPick: (c) => context.read<AppState>().setColor(c),
        ),
        const SizedBox(height: 12),
        Text('Your friends see this color next to your name and on every ToDo you finish.', style: AppText.hint.copyWith(height: 1.45)),
      ],
    );
  }
}
