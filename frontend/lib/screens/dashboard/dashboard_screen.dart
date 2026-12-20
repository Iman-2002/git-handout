import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/calendar.dart';
import '../../widgets/dashed.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';
import '../home/home_shell.dart';
import '../todo/edit_todo_screen.dart';
import '../todo/new_todo_screen.dart';
import '../todo/todo_detail_screen.dart';
import 'month_view_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final day = state.selectedDay;
    final todos = state.todosOn(day);
    final doneCount = todos.where(state.isDoneByMe).length;

    return Scaffold(
      floatingActionButton: _AddButton(onTap: () => openNewTodo(context)),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Fmt.longDate(state.now), style: AppText.hint.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text('Hi ${state.me.name}', style: AppText.title),
                    ],
                  ),
                ),
                Tooltip(
                  message: 'Profile',
                  child: InkResponse(
                    onTap: () => HomeShell.of(context)?.selectTab(2),
                    radius: 28,
                    child: PersonAvatar(initial: state.me.initial, color: state.accent, size: 44),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MonthViewScreen())),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.expand_more_rounded, color: AppColors.carbon),
                label: Text(Fmt.monthYear(day), style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
              ),
            ),
            DayStrip(
              selected: day,
              onSelect: state.selectDay,
              busyDays: state.todos.map((t) => t.date).toSet(),
            ),
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(child: Text(Fmt.dayHeading(day, state.now), style: AppText.heading)),
                if (todos.isNotEmpty) Text('$doneCount of ${todos.length} done', style: AppText.hint.copyWith(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 14),
            if (todos.isEmpty)
              const _EmptyDay()
            else
              for (final t in todos) ...[
                TodoCard(todo: t),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}

void openNewTodo(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(fullscreenDialog: true, builder: (_) => const NewTodoScreen()));
}

void openTodo(BuildContext context, Todo t) {
  final state = context.read<AppState>();
  final page = t.isShared || t.ownerId != state.me.id ? TodoDetailScreen(todoId: t.id) : EditTodoScreen(todoId: t.id);
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      label: 'Add ToDo',
      child: Material(
        color: AppColors.white,
        elevation: 6,
        shadowColor: const Color(0x33252525),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: accent, width: 2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: const SizedBox(width: 60, height: 60, child: Icon(Icons.add_rounded, size: 30, color: AppColors.carbon)),
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          const SizedBox(
            width: 96,
            height: 96,
            child: DashedBox(radius: 28, padding: EdgeInsets.zero, child: Center(child: Icon(Icons.check_rounded, size: 40, color: Color(0xFFB5B0A3)))),
          ),
          const SizedBox(height: 14),
          Text('Nothing to-do yet', style: AppText.heading),
          const SizedBox(height: 8),
          SizedBox(
            width: 260,
            child: Text(
              'Add a ToDo for this day. Do it alone or invite friends to do it with you.',
              textAlign: TextAlign.center,
              style: AppText.bodyMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// One ToDo on the dashboard.
class TodoCard extends StatelessWidget {
  const TodoCard({super.key, required this.todo});

  final Todo todo;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final mine = state.isDoneByMe(todo);
    final overdue = !mine && todo.isOverdue(state.now);
    final ids = todo.participants.map((p) => p.userId);
    final colors = state.colorsFor(ids);

    final List<Color?> segments;
    final dashed = <int>{};
    if (todo.kind == TodoKind.split) {
      segments = [
        for (final p in todo.parts) p.done && p.assigneeId != null ? colors[p.assigneeId] : null,
      ];
      for (var i = 0; i < todo.parts.length; i++) {
        if (todo.parts[i].isOrphan) dashed.add(i);
      }
    } else {
      segments = [for (final p in todo.activeParticipants) p.done ? colors[p.userId] : null];
    }

    final others = todo.activeParticipants.where((p) => p.userId != state.me.id).map((p) => state.nameOf(p.userId)).toList();
    final sub = [
      if (todo.note.isNotEmpty) todo.note,
      if (others.isNotEmpty) 'with ${others.join(', ')}',
    ].join(' · ');

    return AppCard(
      onTap: () => openTodo(context, todo),
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TogetherCheckbox(
            checked: mine,
            color: state.accent,
            onTap: () => state.toggleMine(todo),
            semanticLabel: '${mine ? 'Uncheck' : 'Check'} ${todo.title}',
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          todo.title,
                          style: GoogleFonts.outfit(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: mine ? AppColors.faint : AppColors.carbon,
                            decoration: mine ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                      if (todo.due != null && !mine && Fmt.sameDay(todo.date, state.now)) _DueLabel(time: todo.due!, overdue: overdue),
                    ],
                  ),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (todo.repeat != Repeat.none) ...[
                          const Icon(Icons.repeat_rounded, size: 14, color: AppColors.muted),
                          const SizedBox(width: 6),
                        ],
                        Expanded(child: Text(sub, style: AppText.hint.copyWith(fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ],
                  if (todo.isShared) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: SegmentBar(segments: segments, height: 6, dashed: dashed)),
                        const SizedBox(width: 10),
                        Text('${todo.doneUnits}/${todo.totalUnits}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DueLabel extends StatelessWidget {
  const _DueLabel({required this.time, required this.overdue});

  final TimeOfDay time;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final color = overdue ? AppColors.danger : AppColors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule_rounded, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          overdue ? 'Overdue · ${Fmt.time(time)}' : Fmt.time(time),
          style: GoogleFonts.outfit(fontSize: 13, fontWeight: overdue ? FontWeight.w600 : FontWeight.w500, color: color),
        ),
      ],
    );
  }
}
