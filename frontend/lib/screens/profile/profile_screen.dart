import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';
import '../auth/login_screen.dart';
import '../friends/friends_screen.dart';
import 'account_screens.dart';
import 'done_todos_screen.dart';
import 'my_color_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          children: [
            Center(child: PersonAvatar(initial: state.me.initial, color: state.accent, size: 88, strokeWidth: 3)),
            const SizedBox(height: 10),
            Text(state.me.name, textAlign: TextAlign.center, style: AppText.title.copyWith(fontSize: 26)),
            Text('@${state.me.username}', textAlign: TextAlign.center, style: AppText.bodyMuted),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _Stat(value: '${state.history.length + 24}', label: 'ToDos done', onTap: () => _push(context, const DoneTodosScreen()))),
                const SizedBox(width: 10),
                Expanded(child: _Stat(value: '${state.friends.length}', label: 'Friends', onTap: () => _push(context, const FriendsScreen()))),
              ],
            ),
            const SizedBox(height: 28),
            const SectionLabel('Account'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _Row(
                    title: 'My color',
                    trailing: Container(width: 22, height: 22, decoration: BoxDecoration(color: state.accent, shape: BoxShape.circle)),
                    onTap: () => _push(context, const MyColorScreen()),
                  ),
                  const Divider(),
                  _Row(title: 'Change username', onTap: () => _push(context, const ChangeUsernameScreen())),
                  const Divider(),
                  _Row(title: 'Change email', onTap: () => _push(context, const ChangeEmailScreen())),
                  const Divider(),
                  _Row(title: 'Change password', onTap: () => _push(context, const ChangePasswordScreen())),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _OutlineAction(
                    label: 'Log out',
                    onTap: () => Navigator.of(context, rootNavigator: true)
                        .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: _OutlineAction(label: 'Delete account', danger: true, onTap: () => _push(context, const DeleteAccountScreen()))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700)),
          Text(label, style: AppText.hint.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.onTap, this.trailing});

  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            Expanded(child: Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500))),
            if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
            const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
          ],
        ),
      ),
    );
  }
}

class _OutlineAction extends StatelessWidget {
  const _OutlineAction({required this.label, required this.onTap, this.danger = false});

  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.stone, width: 1.5),
          foregroundColor: danger ? AppColors.danger : AppColors.carbon,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}
