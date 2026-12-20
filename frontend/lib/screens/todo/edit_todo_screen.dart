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
import '../../widgets/inputs.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';
import 'due_picker_sheet.dart';
import 'invite_friends_sheet.dart';

/// Edit a ToDo I own.
class EditTodoScreen extends StatefulWidget {
  const EditTodoScreen({super.key, required this.todoId});

  final String todoId;

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen> {
  late final TextEditingController _title;
  late final TextEditingController _note;
  late DateTime _date;
  TimeOfDay? _due;
  late Repeat _repeat;

  @override
  void initState() {
    super.initState();
    final t = context.read<AppState>().todoById(widget.todoId)!;
    _title = TextEditingController(text: t.title);
    _note = TextEditingController(text: t.note);
    _date = t.date;
    _due = t.due;
    _repeat = t.repeat;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final r = await showDuePicker(context, date: _date, time: _due, today: context.read<AppState>().now);
    if (r == null) return;
    setState(() {
      _date = r.date;
      _due = r.cleared ? null : r.time;
    });
  }

  void _save(Todo t) {
    context.read<AppState>().updateTodo(
          t,
          title: _title.text.trim().isEmpty ? t.title : _title.text.trim(),
          note: _note.text.trim(),
          date: _date,
          due: _due,
          clearDue: _due == null,
          repeat: _repeat,
        );
    Navigator.of(context).pop();
  }

  Future<void> _delete(Todo t) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete “${t.title}”?',
      message: t.repeat == Repeat.none
          ? 'This deletes the ToDo. Your done history stays. This can\'t be undone.'
          : 'This deletes the ToDo and all its ${t.repeat.label.toLowerCase()} repeats. Your done history stays. This can\'t be undone.',
      confirmLabel: 'Delete ToDo',
      cancelLabel: 'Keep it',
    );
    if (!ok || !mounted) return;
    context.read<AppState>().deleteTodo(t);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final t = state.todoById(widget.todoId);
    if (t == null) return const Scaffold();
    final active = t.activeParticipants;
    final colors = state.colorsFor(active.map((p) => p.userId));

    return FormPage(
      title: 'Edit ToDo',
      trailing: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Text('Your ToDo', style: AppText.hint.copyWith(fontSize: 14)),
      ),
      bottom: [
        AppButton.primary(label: 'Save changes', onPressed: () => _save(t)),
        QuietButton(label: 'Delete ToDo', danger: true, onPressed: () => _delete(t)),
      ],
      children: [
        LabeledField(label: 'Title', controller: _title),
        const SizedBox(height: 14),
        LabeledField(label: 'Note', controller: _note),
        const SizedBox(height: 14),
        Text('Due', style: AppText.label),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: PickerField(icon: Icons.calendar_today_outlined, text: Fmt.shortDate(_date), onTap: _pickDue)),
            const SizedBox(width: 8),
            PickerField(icon: Icons.schedule_rounded, text: _due == null ? 'Any time' : Fmt.time(_due!), onTap: _pickDue, width: 128),
          ],
        ),
        const SizedBox(height: 18),
        Text('Repeat', style: AppText.label),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < Repeat.values.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: ChoiceTile(
                  label: Repeat.values[i].label,
                  height: 42,
                  selected: _repeat == Repeat.values[i],
                  onTap: () => setState(() => _repeat = Repeat.values[i]),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        Text('Participants', style: AppText.label),
        const SizedBox(height: 8),
        for (final p in active)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              radius: 16,
              child: Row(
                children: [
                  PersonAvatar(initial: state.initialOf(p.userId), color: colors[p.userId] ?? state.accent, size: 36),
                  const SizedBox(width: 12),
                  Expanded(child: Text(state.nameOf(p.userId), style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500))),
                  Text(p.userId == t.ownerId ? 'Owner' : (p.done ? 'Done' : 'Open'), style: AppText.hint.copyWith(fontSize: 14)),
                ],
              ),
            ),
          ),
        Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => showInviteFriendsSheet(context, t),
            child: DashedBox(
              radius: 16,
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_rounded, size: 20, color: AppColors.carbon),
                  const SizedBox(width: 8),
                  Text('Do it to-gether', style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
