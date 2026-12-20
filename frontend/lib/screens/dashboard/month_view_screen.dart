import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/buttons.dart';
import '../../widgets/calendar.dart';
import '../../widgets/layout.dart';

class MonthViewScreen extends StatefulWidget {
  const MonthViewScreen({super.key});

  @override
  State<MonthViewScreen> createState() => _MonthViewScreenState();
}

class _MonthViewScreenState extends State<MonthViewScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _selected = state.selectedDay;
    _month = DateTime(_selected.year, _selected.month);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final items = state.todosOn(_selected);

    return FormPage(
      title: Fmt.monthYear(_month),
      close: true,
      bottom: [
        AppButton.primary(
          label: 'Show this day',
          onPressed: () {
            state.selectDay(_selected);
            Navigator.of(context).pop();
          },
        ),
      ],
      children: [
        MonthGrid(
          month: _month,
          today: state.now,
          selected: _selected,
          showTitle: false,
          cellHeight: 52,
          onMonthChanged: (m) => setState(() => _month = m),
          onSelect: (d) => setState(() => _selected = d),
          dotsFor: (d) => [
            for (final t in state.todosOn(d))
              t.isShared ? state.colorOf(t.ownerId == state.me.id ? state.me.id : t.ownerId) : AppColors.carbon,
          ],
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${Fmt.shortDate(_selected)}${Fmt.sameDay(_selected, state.now) ? ' · To-day' : ''}',
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    items.isEmpty ? 'Nothing to-do' : '${items.length} ${items.length == 1 ? 'ToDo' : 'ToDos'}',
                    style: AppText.hint.copyWith(fontSize: 14),
                  ),
                ],
              ),
              for (final t in items) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: t.isShared ? state.colorOf(t.ownerId) : AppColors.carbon,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t.title, style: GoogleFonts.outfit(fontSize: 15))),
                    Text(
                      state.isDoneByMe(t) ? 'done' : (t.due != null ? 'Due ${Fmt.time(t.due!)}' : ''),
                      style: AppText.hint,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
