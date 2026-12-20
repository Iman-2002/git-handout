import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import 'friend_picker.dart';

/// Bottom sheet "Do it to-gether" – invite friends to an existing ToDo.
Future<void> showInviteFriendsSheet(BuildContext context, Todo todo) {
  return showTogetherSheet<void>(context, builder: (_) => _InviteFriends(todo: todo));
}

class _InviteFriends extends StatefulWidget {
  const _InviteFriends({required this.todo});

  final Todo todo;

  @override
  State<_InviteFriends> createState() => _InviteFriendsState();
}

class _InviteFriendsState extends State<_InviteFriends> {
  final Set<String> _selected = {};
  late TodoKind _kind = widget.todo.kind == TodoKind.solo ? TodoKind.each : widget.todo.kind;

  @override
  Widget build(BuildContext context) {
    final already = widget.todo.activeParticipants.map((p) => p.userId).toSet();
    final n = _selected.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Do it to-gether', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('Invite friends to “${widget.todo.title}”.', style: GoogleFonts.outfit(fontSize: 14, color: AppColors.muted)),
        if (widget.todo.kind == TodoKind.solo) ...[
          const SizedBox(height: 18),
          Text('How do you share it?', style: AppText.label),
          const SizedBox(height: 8),
          KindPicker(value: _kind, withHints: true, onChanged: (k) => setState(() => _kind = k)),
        ],
        const SizedBox(height: 18),
        Text('Friends', style: AppText.label),
        const SizedBox(height: 8),
        FriendPicker(
          selected: _selected,
          exclude: already,
          onToggle: (id) => setState(() => _selected.contains(id) ? _selected.remove(id) : _selected.add(id)),
        ),
        const SizedBox(height: 12),
        AppButton.primary(
          label: n == 0 ? 'Choose friends' : 'Invite $n ${n == 1 ? 'friend' : 'friends'}',
          onPressed: n == 0
              ? null
              : () {
                  context.read<AppState>().inviteToTodo(widget.todo, _selected.toList(), _kind);
                  Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}
