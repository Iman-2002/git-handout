import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/dashed.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';
import 'edit_todo_screen.dart';
import 'new_todo_screen.dart';

/// Detail of a shared ToDo. Handles both kinds:
/// * "Each does their own" – one row per person, people who left are faded.
/// * "Split into parts"    – one card per part, orphaned parts stay visible.
class TodoDetailScreen extends StatefulWidget {
  const TodoDetailScreen({super.key, required this.todoId});

  final String todoId;

  @override
  State<TodoDetailScreen> createState() => _TodoDetailScreenState();
}

class _TodoDetailScreenState extends State<TodoDetailScreen> {
  final Set<String> _asked = {};

  Future<void> _leave(Todo t) async {
    final state = context.read<AppState>();
    final others = t.activeParticipants.where((p) => p.userId != state.me.id).map((p) => state.nameOf(p.userId)).toList();
    final ok = await showConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      danger: true,
      title: 'Leave “${t.title}”?',
      message: '${others.isEmpty ? 'The others' : others.join(' and ')} can still finish it to-gether. '
          'If you had a part, it stays open for them to take over.',
      confirmLabel: 'Leave ToDo',
      cancelLabel: 'Stay',
    );
    if (!ok || !mounted) return;
    state.leaveTodo(t);
    Navigator.of(context).pop();
  }

  void _openMenu(Todo t) {
    showTogetherSheet<void>(
      context,
      builder: (sheetContext) => Consumer<AppState>(
        builder: (consumerContext, s, child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.title, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('Created by ${s.nameOf(t.ownerId)} · you\'re a participant', style: AppText.hint.copyWith(fontSize: 14)),
            const SizedBox(height: 8),
            _MenuRow(
              icon: Icons.notifications_none_rounded,
              title: 'Reminders',
              subtitle: t.remindersOn ? 'On · max. 1 per day' : 'Muted for this ToDo',
              trailing: TogetherSwitch(value: t.remindersOn, semanticLabel: 'Reminders for this ToDo', onChanged: (v) => s.setReminders(t, v)),
            ),
            const Divider(),
            _MenuRow(
              icon: Icons.copy_rounded,
              title: 'Copy as my own ToDo',
              trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.faint),
              onTap: () {
                Navigator.pop(sheetContext);
                Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NewTodoScreen()));
              },
            ),
            const Divider(),
            _MenuRow(
              icon: Icons.logout_rounded,
              title: 'Leave this ToDo',
              danger: true,
              onTap: () {
                Navigator.pop(sheetContext);
                _leave(t);
              },
            ),
            const SizedBox(height: 12),
            AppButton.secondary(label: 'Close', onPressed: () => Navigator.pop(sheetContext)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = state.todoById(widget.todoId);
    if (t == null) return const Scaffold();
    final isOwner = t.ownerId == state.me.id;
    final colors = state.colorsFor(t.participants.map((p) => p.userId));
    final done = t.isCompleted;
    final mine = state.isDoneByMe(t);
    final orphans = t.parts.where((p) => p.isOrphan).toList();

    final headline = done
        ? 'Done to-gether!'
        : t.kind == TodoKind.split
            ? (orphans.isNotEmpty ? '${orphans.length} part${orphans.length == 1 ? '' : 's'} without owner' : (mine ? 'Almost there' : 'Waiting for you'))
            : (mine ? 'Waiting for the others' : 'Waiting for you');

    return FormPage(
      title: t.title,
      subtitle: t.note.isEmpty ? null : t.note,
      trailing: isOwner
          ? IconTap(
              icon: Icons.edit_outlined,
              tooltip: 'Edit ToDo',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => EditTodoScreen(todoId: t.id))),
            )
          : IconTap(icon: Icons.more_horiz_rounded, tooltip: 'More options', onTap: () => _openMenu(t)),
      bottom: [
        if (t.kind != TodoKind.split)
          AppButton.primary(label: mine ? 'Undo my check' : 'Check it off', onPressed: () => state.toggleMine(t)),
        if (!isOwner) QuietButton(label: 'Leave this ToDo', onPressed: () => _leave(t)),
      ],
      children: [
        Text('Created by ${state.nameOf(t.ownerId)} · ${Fmt.shortDate(t.date)}', style: AppText.hint.copyWith(fontSize: 14)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _Tag(
              icon: t.kind == TodoKind.split ? Icons.call_split_rounded : Icons.groups_outlined,
              text: t.kind == TodoKind.split ? 'Split into parts' : 'Everyone does their own',
            ),
            if (t.due != null)
              _Tag(
                icon: Icons.schedule_rounded,
                text: t.isOverdue(state.now) && !done ? 'Overdue · ${Fmt.time(t.due!)}' : 'Due ${Fmt.time(t.due!)}',
                danger: t.isOverdue(state.now) && !done,
              ),
            _Tag(icon: Icons.repeat_rounded, text: t.repeat == Repeat.none ? 'No repeat' : t.repeat.label),
          ],
        ),
        if (orphans.isNotEmpty) ...[
          const SizedBox(height: 16),
          DashedBox(
            background: AppColors.white,
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: '${state.nameOf(orphans.first.formerAssigneeId ?? '')} left this ToDo. ',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const TextSpan(text: 'Their part is still open. Someone has to take it over before it\'s done to-gether.'),
                    ]),
                    style: GoogleFonts.outfit(fontSize: 14, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: Text(headline, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600))),
            Text(
              '${t.doneUnits} of ${t.totalUnits}${t.kind == TodoKind.split ? ' parts' : ''}',
              style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (t.kind == TodoKind.split)
          ..._parts(t, state, colors)
        else
          ..._members(t, state, colors),
      ],
    );
  }

  List<Widget> _members(Todo t, AppState state, Map<String, Color> colors) {
    final active = t.activeParticipants;
    final left = t.participants.where((p) => p.left).toList();
    return [
      SegmentBar(segments: [for (final p in active) p.done ? colors[p.userId] : null]),
      const SizedBox(height: 12),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            for (final p in active)
              SizedBox(
                height: 54,
                child: Row(
                  children: [
                    PersonAvatar(initial: state.initialOf(p.userId), color: colors[p.userId] ?? state.accent, size: 38),
                    const SizedBox(width: 12),
                    Expanded(child: Text(state.nameOf(p.userId), style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500))),
                    Text(
                      p.done ? (p.doneAt != null ? 'Done ${Fmt.clock(p.doneAt!)}' : 'Done') : 'Open',
                      style: AppText.hint.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            for (final p in left) ...[
              const Divider(),
              SizedBox(
                height: 60,
                child: Row(
                  children: [
                    PersonAvatar(initial: state.initialOf(p.userId), color: AppColors.stone, size: 38, dashed: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${state.nameOf(p.userId)} left', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.muted)),
                          Text('No longer counted. Nothing to take over.', style: AppText.hint),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _parts(Todo t, AppState state, Map<String, Color> colors) {
    return [
      SegmentBar(
        segments: [for (final p in t.parts) p.done && p.assigneeId != null ? colors[p.assigneeId] : null],
        dashed: {for (var i = 0; i < t.parts.length; i++) if (t.parts[i].isOrphan) i},
      ),
      const SizedBox(height: 14),
      for (final part in t.parts) ...[
        _PartCard(
          todo: t,
          part: part,
          color: part.assigneeId == null ? AppColors.stone : (colors[part.assigneeId] ?? state.accent),
          asked: _asked.contains(part.id),
          onAsk: () {
            setState(() => _asked.add(part.id));
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('We asked ${state.nameOf(t.ownerId)} about “${part.title}”.')));
          },
        ),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 4),
      Text(
        'Parts from people who left stay visible until someone finishes them.',
        textAlign: TextAlign.center,
        style: AppText.hint.copyWith(height: 1.45),
      ),
    ];
  }
}

class _PartCard extends StatelessWidget {
  const _PartCard({required this.todo, required this.part, required this.color, required this.asked, required this.onAsk});

  final Todo todo;
  final TodoPart part;
  final Color color;
  final bool asked;
  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final mine = part.assigneeId == state.me.id;
    final orphan = part.isOrphan;
    final takenOver = mine && part.formerAssigneeId != null;
    final who = orphan
        ? '${state.nameOf(part.formerAssigneeId ?? '')} left · nobody is on it'
        : '${state.nameOf(part.assigneeId!)}${takenOver ? ' · taken over from ${state.nameOf(part.formerAssigneeId!)}' : ''} · ${part.done ? 'done' : 'open'}';

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TogetherCheckbox(
              checked: part.done,
              color: color,
              dashed: orphan,
              size: 28,
              semanticLabel: '${part.done ? 'Uncheck' : 'Check'} ${part.title}',
              onTap: mine ? () => state.togglePart(todo, part) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    part.title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: part.done ? AppColors.faint : AppColors.carbon,
                      decoration: part.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(who, style: AppText.hint),
                ],
              ),
            ),
            PersonAvatar(
              initial: state.initialOf(part.assigneeId ?? part.formerAssigneeId ?? '?'),
              color: color,
              size: 34,
              dashed: orphan,
            ),
          ],
        ),
        if (orphan) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: AppButton.primary(label: 'I\'ll do it', height: 44, onPressed: () => state.takeOverPart(part))),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton.secondary(
                  label: asked ? '${state.nameOf(todo.ownerId)} asked ✓' : 'Ask ${state.nameOf(todo.ownerId)}',
                  height: 44,
                  onPressed: asked ? null : onAsk,
                ),
              ),
            ],
          ),
        ],
      ],
    );

    if (orphan) {
      return DashedBox(background: AppColors.white, padding: const EdgeInsets.all(14), child: content);
    }
    return AppCard(padding: const EdgeInsets.all(14), radius: 16, child: content);
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.icon, required this.text, this.danger = false});

  final IconData icon;
  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.body;
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: danger ? AppColors.danger : AppColors.dust),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(text, style: GoogleFonts.outfit(fontSize: 14, color: color, fontWeight: danger ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.title, this.subtitle, this.trailing, this.onTap, this.danger = false});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.carbon;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500, color: color)),
                  if (subtitle != null) Text(subtitle!, style: AppText.hint),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
