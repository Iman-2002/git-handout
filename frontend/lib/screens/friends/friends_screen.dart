import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';
import 'friend_search_screen.dart';

class FriendsScreen extends StatelessWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final colors = state.colorsFor(state.friends.map((f) => f.id));

    return FormPage(
      title: 'Friends',
      children: [
        Material(
          color: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.stone, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FriendSearchScreen())),
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  const SizedBox(width: 14),
                  const Icon(Icons.search_rounded, size: 20, color: AppColors.muted),
                  const SizedBox(width: 10),
                  Text('Add friend by username', style: GoogleFonts.outfit(fontSize: 16, color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final f in state.friends)
          Container(
            height: 66,
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.dust))),
            child: Row(
              children: [
                PersonAvatar(initial: f.initial, color: colors[f.id] ?? f.color.color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.name, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(_sharedLabel(state.sharedTodosWith(f.id)), style: GoogleFonts.outfit(fontSize: 13, color: AppColors.muted)),
                    ],
                  ),
                ),
                IconTap(
                  icon: Icons.delete_outline_rounded,
                  tooltip: 'Remove ${f.name}',
                  color: AppColors.faint,
                  size: 22,
                  onTap: () async {
                    final shared = state.sharedTodosWith(f.id);
                    final ok = await showConfirmDialog(
                      context,
                      leading: PersonAvatar(initial: f.initial, color: colors[f.id] ?? f.color.color, size: 52),
                      title: 'Remove ${f.name}?',
                      message: 'Your ${_sharedLabel(shared, lower: true)} keep going. Open invitations between you are withdrawn, '
                          'and ${f.name} can\'t invite you anymore.',
                      confirmLabel: 'Remove friend',
                    );
                    if (ok) state.removeFriend(f);
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _sharedLabel(int n, {bool lower = false}) {
    if (n == 0) return lower ? 'ToDos (none right now)' : 'No ToDos to-gether yet';
    return '$n ${n == 1 ? 'ToDo' : 'ToDos'} to-gether';
  }
}
