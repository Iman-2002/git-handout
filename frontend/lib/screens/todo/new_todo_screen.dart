import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/inputs.dart';
import '../../widgets/layout.dart';
import 'due_picker_sheet.dart';
import 'friend_picker.dart';

class NewTodoScreen extends StatefulWidget {
  const NewTodoScreen({super.key});

  @override
  State<NewTodoScreen> createState() => _NewTodoScreenState();
}

class _NewTodoScreenState extends State<NewTodoScreen> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  late DateTime _date;
  TimeOfDay? _due = const TimeOfDay(hour: 18, minute: 0);
  Repeat _repeat = Repeat.none;
  final Set<String> _friends = {};
  TodoKind _kind = TodoKind.each;

  @override
  void initState() {
    super.initState();
    _date = context.read<AppState>().selectedDay;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final state = context.read<AppState>();
    final r = await showDuePicker(context, date: _date, time: _due, today: state.now);
    if (r == null) return;
    setState(() {
      _date = r.date;
      _due = r.cleared ? null : r.time;
    });
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    context.read<AppState>().addTodo(
          title: _title.text,
          note: _note.text,
          date: _date,
          due: _due,
          repeat: _repeat,
          friendIds: _friends.toList(),
          sharedKind: _kind,
        );
    Navigator.of(context).pop();
    if (_friends.isNotEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text('Invited ${_friends.length} ${_friends.length == 1 ? 'friend' : 'friends'} – let\'s do it to-gether!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = _friends.length;
    return FormPage(
      title: 'New ToDo',
      close: true,
      bottom: [AppButton.primary(label: n == 0 ? 'Add ToDo' : 'Add & invite $n', onPressed: _save)],
      children: [
        LabeledField(label: 'Title', controller: _title, hint: 'e.g. Walking', autofocus: true),
        const SizedBox(height: 14),
        LabeledField(label: 'Note', controller: _note, hint: 'Optional'),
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
        RepeatPicker(value: _repeat, onChanged: (r) => setState(() => _repeat = r)),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: Text('Do it to-gether with', style: AppText.label)),
            Text('$n selected', style: AppText.hint),
          ],
        ),
        const SizedBox(height: 8),
        FriendPicker(
          selected: _friends,
          onToggle: (id) => setState(() => _friends.contains(id) ? _friends.remove(id) : _friends.add(id)),
        ),
        if (n > 0) ...[
          const SizedBox(height: 4),
          KindPicker(value: _kind, onChanged: (k) => setState(() => _kind = k)),
        ],
      ],
    );
  }
}
