import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/layout.dart';
import '../auth/login_screen.dart';

void _saved(BuildContext context, String text) {
  final messenger = ScaffoldMessenger.of(context);
  Navigator.of(context).pop();
  messenger.showSnackBar(SnackBar(content: Text(text)));
}

// ------------------------------------------------------------------ username

class ChangeUsernameScreen extends StatefulWidget {
  const ChangeUsernameScreen({super.key});

  @override
  State<ChangeUsernameScreen> createState() => _ChangeUsernameScreenState();
}

class _ChangeUsernameScreenState extends State<ChangeUsernameScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final value = _ctrl.text.trim().replaceFirst('@', '');
    final taken = state.isUsernameTaken(value);
    final valid = value.length >= 3 && !taken && value != state.me.username;

    return FormPage(
      title: 'Change username',
      subtitle: 'Friends find you by your username.',
      bottom: [
        AppButton.primary(
          label: 'Save username',
          onPressed: valid
              ? () {
                  state.updateProfile(username: value);
                  _saved(context, 'Username changed to @$value');
                }
              : null,
        ),
        QuietButton(label: 'Cancel', onPressed: () => Navigator.of(context).pop()),
      ],
      children: [
        ReadOnlyField(label: 'Current username', value: '@${state.me.username}'),
        const SizedBox(height: 16),
        LabeledField(
          label: 'New username',
          controller: _ctrl,
          hint: 'e.g. tim.kaya',
          autofocus: true,
          onChanged: (_) => setState(() {}),
          helper: value.isEmpty
              ? null
              : taken
                  ? Text('@$value is already taken', style: GoogleFonts.outfit(fontSize: 13, color: AppColors.danger))
                  : CheckLine(text: '@$value is available', ok: value.length >= 3),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ email

class ChangeEmailScreen extends StatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final _mail = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _mail.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final valid = _mail.text.contains('@') && _mail.text.contains('.') && _pass.text.isNotEmpty;
    return FormPage(
      title: 'Change email',
      subtitle: 'We\'ll send a link to the new address to confirm it.',
      bottom: [
        AppButton.primary(
          label: 'Send confirmation',
          onPressed: valid ? () => _saved(context, 'Check ${_mail.text.trim()} to confirm.') : null,
        ),
        QuietButton(label: 'Cancel', onPressed: () => Navigator.of(context).pop()),
      ],
      children: [
        ReadOnlyField(label: 'Current email', value: state.me.email),
        const SizedBox(height: 16),
        LabeledField(
          label: 'New email',
          controller: _mail,
          keyboardType: TextInputType.emailAddress,
          autofocus: true,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        LabeledField(
          label: 'Password',
          controller: _pass,
          obscure: true,
          hint: 'Confirm with your password',
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ password

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _new.text;
    final longEnough = n.length >= 8;
    final hasNumber = RegExp(r'\d').hasMatch(n);
    final different = n.isNotEmpty && n != _old.text;
    final same = n.isNotEmpty && n == _repeat.text;
    final valid = longEnough && hasNumber && different && same;

    return FormPage(
      title: 'Change password',
      bottom: [
        AppButton.primary(label: 'Save password', onPressed: valid ? () => _saved(context, 'Password changed') : null),
        QuietButton(label: 'Cancel', onPressed: () => Navigator.of(context).pop()),
      ],
      children: [
        LabeledField(label: 'Current password', controller: _old, obscure: true, onChanged: (_) => setState(() {})),
        const SizedBox(height: 14),
        LabeledField(label: 'New password', controller: _new, obscure: true, onChanged: (_) => setState(() {})),
        const SizedBox(height: 12),
        CheckLine(text: 'At least 8 characters', ok: longEnough),
        CheckLine(text: 'Contains a number', ok: hasNumber),
        CheckLine(text: 'Different from your old password', ok: different),
        const SizedBox(height: 10),
        LabeledField(
          label: 'Repeat new password',
          controller: _repeat,
          obscure: true,
          hint: 'Type it again',
          onChanged: (_) => setState(() {}),
          helper: _repeat.text.isEmpty ? null : CheckLine(text: same ? 'Passwords match' : 'Passwords don\'t match yet', ok: same),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ delete

class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final ok = _confirm.text.trim().replaceFirst('@', '') == state.me.username;
    final points = [
      'Your own ToDos and your done history are deleted.',
      'You leave all ToDos to-gether. Your friends can still finish them.',
      'Your ${state.friends.length} friends won\'t see you anymore.',
    ];

    return FormPage(
      title: 'Delete account',
      subtitle: 'This can\'t be undone. Here\'s what happens:',
      bottom: [
        AppButton.danger(
          label: 'Delete my account',
          height: 56,
          onPressed: ok
              ? () {
                  state.reset();
                  Navigator.of(context, rootNavigator: true)
                      .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                }
              : null,
        ),
        QuietButton(label: 'Keep my account', onPressed: () => Navigator.of(context).pop()),
      ],
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < points.length; i++) ...[
                if (i > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 7),
                        decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(points[i], style: GoogleFonts.outfit(fontSize: 15, height: 1.4))),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        LabeledField(
          label: 'Type your username to confirm',
          controller: _confirm,
          hint: state.me.username,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}
