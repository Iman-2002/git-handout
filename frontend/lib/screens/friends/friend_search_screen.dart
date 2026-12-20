import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';

/// Search people by username and add them.
///
/// Covers the rules from the feedback: no duplicate requests, already-friends,
/// and mutual requests (if they asked you, the button says "Accept").
class FriendSearchScreen extends StatefulWidget {
  const FriendSearchScreen({super.key});

  @override
  State<FriendSearchScreen> createState() => _FriendSearchScreenState();
}

class _FriendSearchScreenState extends State<FriendSearchScreen> {
  final _query = TextEditingController(text: 'ali');

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final q = _query.text.trim().toLowerCase().replaceFirst('@', '');
    final results = q.isEmpty
        ? <Friend>[]
        : state.directory.where((p) => p.name.toLowerCase().contains(q) || p.username.toLowerCase().contains(q)).toList();
    final colors = state.colorsFor(results.map((r) => r.id));

    return FormPage(
      title: 'Add friend',
      children: [
        TextField(
          controller: _query,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          style: GoogleFonts.outfit(fontSize: 16),
          decoration: const InputDecoration(
            hintText: 'Search by username',
            prefixIcon: Icon(Icons.search_rounded, color: AppColors.carbon),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          q.isEmpty ? 'Type a username to find friends' : '${results.length} ${results.length == 1 ? 'result' : 'results'}',
          style: AppText.hint,
        ),
        const SizedBox(height: 4),
        if (q.isNotEmpty && results.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Column(
              children: [
                Text('No one found', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Check the spelling, or ask your friend for their exact username.', textAlign: TextAlign.center, style: AppText.bodyMuted),
              ],
            ),
          ),
        for (final p in results)
          Container(
            constraints: const BoxConstraints(minHeight: 72),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.dust))),
            child: Row(
              children: [
                PersonAvatar(initial: p.initial, color: colors[p.id] ?? p.color.color, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(_sub(p, state.relationTo(p.id)), style: AppText.hint),
                    ],
                  ),
                ),
                _action(context, state, p),
              ],
            ),
          ),
      ],
    );
  }

  String _sub(Friend p, Relation r) => switch (r) {
        Relation.outgoing => '@${p.username} · request sent',
        Relation.incoming => '@${p.username} · wants to be your friend',
        _ => '@${p.username}',
      };

  Widget _action(BuildContext context, AppState state, Friend p) {
    final r = state.relationTo(p.id);
    if (r == Relation.friend) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 16, color: AppColors.muted),
          const SizedBox(width: 4),
          Text('Friends', style: AppText.hint.copyWith(fontSize: 14)),
        ],
      );
    }
    return SizedBox(
      width: 112,
      child: switch (r) {
        Relation.none => AppButton.primary(label: 'Add', height: 44, onPressed: () => state.sendFriendRequest(p.id)),
        Relation.outgoing => AppButton.secondary(label: 'Requested', height: 44, onPressed: () => state.cancelFriendRequest(p.id)),
        _ => AppButton.primary(label: 'Accept', height: 44, onPressed: () => state.acceptFriend(p.id)),
      },
    );
  }
}
