import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../../utils/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/calendar.dart';
import '../../widgets/layout.dart';

/// Result of the due picker. `cleared` = "No due date".
class DueResult {
  const DueResult({required this.date, this.time, this.cleared = false});

  final DateTime date;
  final TimeOfDay? time;
  final bool cleared;
}

Future<DueResult?> showDuePicker(BuildContext context, {required DateTime date, TimeOfDay? time, required DateTime today}) {
  return showTogetherSheet<DueResult>(
    context,
    builder: (_) => _DuePicker(initialDate: date, initialTime: time, today: today),
  );
}

class _DuePicker extends StatefulWidget {
  const _DuePicker({required this.initialDate, required this.initialTime, required this.today});

  final DateTime initialDate;
  final TimeOfDay? initialTime;
  final DateTime today;

  @override
  State<_DuePicker> createState() => _DuePickerState();
}

class _DuePickerState extends State<_DuePicker> {
  static const _quick = [TimeOfDay(hour: 9, minute: 0), TimeOfDay(hour: 12, minute: 0), TimeOfDay(hour: 18, minute: 0), TimeOfDay(hour: 20, minute: 0)];

  late DateTime _date = widget.initialDate;
  late DateTime _month = DateTime(widget.initialDate.year, widget.initialDate.month);
  late bool _timeOn = widget.initialTime != null;
  late TimeOfDay _time = widget.initialTime ?? const TimeOfDay(hour: 18, minute: 0);
  late bool _custom = widget.initialTime != null && !_quick.contains(widget.initialTime);

  void _step({int hours = 0, int minutes = 0}) {
    final total = (_time.hour * 60 + _time.minute + hours * 60 + minutes) % (24 * 60);
    setState(() {
      _custom = true;
      _time = TimeOfDay(hour: total ~/ 60, minute: total % 60);
    });
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final summary = '${Fmt.shortDate(_date)}${_timeOn ? ' · ${Fmt.time(_time)}' : ''}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Due', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700))),
            Text(summary, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 10),
        MonthGrid(
          month: _month,
          today: widget.today,
          minMonth: widget.today,
          selected: _date,
          blockPast: true,
          cellHeight: 40,
          onMonthChanged: (m) => setState(() => _month = m),
          onSelect: (d) => setState(() => _date = d),
        ),
        const SizedBox(height: 14),
        const Divider(),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: Text('Time', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600))),
            TogetherSwitch(value: _timeOn, semanticLabel: 'Set a time', onChanged: (v) => setState(() => _timeOn = v)),
          ],
        ),
        const SizedBox(height: 10),
        if (_timeOn) ...[
          Row(
            children: [
              for (var i = 0; i < _quick.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: ChoiceTile(
                    label: Fmt.time(_quick[i]),
                    selected: !_custom && _time == _quick[i],
                    onTap: () => setState(() {
                      _custom = false;
                      _time = _quick[i];
                    }),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          if (!_custom)
            AppButton.secondary(label: 'Other time…', height: 44, onPressed: () => setState(() => _custom = true))
          else
            Container(
              height: 56,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: accent, width: 2)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StepButton(label: '−', tooltip: 'Earlier hour', onTap: () => _step(hours: -1)),
                  _TimeValue(Fmt.two(_time.hour)),
                  _StepButton(label: '+', tooltip: 'Later hour', onTap: () => _step(hours: 1)),
                  Text(':', style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700)),
                  _StepButton(label: '−', tooltip: 'Earlier minutes', onTap: () => _step(minutes: -5)),
                  _TimeValue(Fmt.two(_time.minute)),
                  _StepButton(label: '+', tooltip: 'Later minutes', onTap: () => _step(minutes: 5)),
                ],
              ),
            ),
        ] else
          Text('Due any time that day.', style: GoogleFonts.outfit(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                label: 'No due date',
                onPressed: () => Navigator.pop(context, DueResult(date: _date, cleared: true)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton.primary(
                label: 'Done',
                height: 52,
                onPressed: () => Navigator.pop(context, DueResult(date: _date, time: _timeOn ? _time : null)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.tooltip, required this.onTap});

  final String label;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: 40,
          height: 40,
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.zero,
              side: const BorderSide(color: AppColors.stone, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              foregroundColor: AppColors.carbon,
            ),
            child: Text(label, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

class _TimeValue extends StatelessWidget {
  const _TimeValue(this.value);

  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 34,
        child: Text(value, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w700)),
      );
}
