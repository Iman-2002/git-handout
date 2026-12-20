import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/dashed.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';
import '../friends/friends_screen.dart';
import '../todo/todo_detail_screen.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          children: [
            Text('Activity', style: AppText.title),
            const SizedBox(height: 24),
            const SectionLabel('Needs your answer'),
            if (state.requests.isEmpty)
              DashedBox(
                child: Text('All caught up. Nothing to answer.', textAlign: TextAlign.center, style: AppText.bodyMuted),
              )
            else
              for (final r in List.of(state.requests)) ...[
                _RequestCard(request: r),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 18),
            const SectionLabel('Earlier', padding: EdgeInsets.only(bottom: 2)),
            for (var i = 0; i < state.log.length; i++) _LogRow(entry: state.log[i], last: i == state.log.length - 1),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request});

  final ActivityRequest request;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final from = state.personById(request.fromId);
    final name = from?.name ?? request.fromId;
    final isInvite = request.type == RequestType.invite;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              PersonAvatar(initial: from?.initial ?? '?', color: state.colorOf(request.fromId)),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (isInvite) ...[
                      const TextSpan(text: ' invited you to '),
                      TextSpan(text: request.todo?.title ?? 'a ToDo', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ] else
                      const TextSpan(text: ' wants to be your friend'),
                  ]),
                  style: GoogleFonts.outfit(fontSize: 15, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton.primary(
                  label: isInvite ? 'Join' : 'Accept',
                  height: 44,
                  onPressed: () {
                    if (isInvite) {
                      final t = state.acceptInvite(request);
                      if (t != null) {
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => TodoDetailScreen(todoId: t.id)));
                      }
                    } else {
                      state.acceptFriend(request.fromId);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('You and $name are friends now.')));
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: AppButton.secondary(label: 'Decline', height: 44, onPressed: () => state.declineRequest(request))),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.entry, required this.last});

  final ActivityLog entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return InkWell(
      onTap: () {
        final Widget page = entry.target == ActivityTarget.friends || entry.todoId == null || state.todoById(entry.todoId!) == null
            ? const FriendsScreen()
            : TodoDetailScreen(todoId: entry.todoId!);
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: last ? null : const Border(bottom: BorderSide(color: AppColors.dust))),
        child: Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: state.colorOf(entry.actorId), shape: BoxShape.circle)),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: state.nameOf(entry.actorId), style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: ' ${entry.text}'),
                ]),
                style: GoogleFonts.outfit(fontSize: 15),
              ),
            ),
            Text(entry.ago, style: AppText.hint),
          ],
        ),
      ),
    );
  }
}
