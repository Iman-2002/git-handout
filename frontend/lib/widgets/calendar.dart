import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../utils/format.dart';
import 'buttons.dart';

/// Week strip on the dashboard (Sunday first, like the design).
class DayStrip extends StatelessWidget {
  const DayStrip({super.key, required this.selected, required this.onSelect, this.busyDays = const {}});

  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  /// Days that get a small dot (have ToDos).
  final Set<DateTime> busyDays;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final start = selected.subtract(Duration(days: selected.weekday % 7));
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Builder(builder: (context) {
                final d = DateTime(start.year, start.month, start.day + i);
                final on = Fmt.sameDay(d, selected);
                final busy = busyDays.any((b) => Fmt.sameDay(b, d));
                return Semantics(
                  selected: on,
                  button: true,
                  label: Fmt.longDate(d),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onSelect(d),
                    child: Container(
                      height: 68,
                      decoration: BoxDecoration(
                        color: on ? AppColors.white : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: on ? accent : Colors.transparent, width: on ? 2 : 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(Fmt.weekdaysMini[d.weekday % 7], style: GoogleFonts.outfit(fontSize: 12, color: AppColors.muted)),
                          const SizedBox(height: 2),
                          Text('${d.day}', style: GoogleFonts.outfit(fontSize: 17, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 3),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(color: busy ? AppColors.carbon : Colors.transparent, shape: BoxShape.circle),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

/// Month grid used by the month view and the due-date picker.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.today,
    required this.onMonthChanged,
    required this.onSelect,
    this.selected,
    this.blockPast = false,
    this.dotsFor,
    this.cellHeight = 44,
    this.showTitle = true,
    this.minMonth,
  });

  /// Any day in the month to show.
  final DateTime month;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onSelect;
  final bool blockPast;
  final List<Color> Function(DateTime day)? dotsFor;
  final double cellHeight;
  final bool showTitle;
  final DateTime? minMonth;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final first = DateTime(month.year, month.month, 1);
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final lead = first.weekday % 7;
    final t = DateTime(today.year, today.month, today.day);
    final canGoBack = minMonth == null || DateTime(month.year, month.month).isAfter(DateTime(minMonth!.year, minMonth!.month));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconTap(
              icon: Icons.chevron_left_rounded,
              tooltip: 'Previous month',
              onTap: canGoBack ? () => onMonthChanged(DateTime(month.year, month.month - 1)) : null,
              color: canGoBack ? AppColors.carbon : AppColors.dust,
            ),
            Expanded(
              child: Text(
                showTitle ? Fmt.monthYear(month) : '',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            IconTap(
              icon: Icons.chevron_right_rounded,
              tooltip: 'Next month',
              onTap: () => onMonthChanged(DateTime(month.year, month.month + 1)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final w in Fmt.weekdaysMini)
              Expanded(child: Center(child: Text(w, style: GoogleFonts.outfit(fontSize: 12, color: AppColors.muted)))),
          ],
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 46 / cellHeight,
          children: [
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var n = 1; n <= days; n++)
              Builder(builder: (context) {
                final d = DateTime(month.year, month.month, n);
                final past = d.isBefore(t);
                final isToday = Fmt.sameDay(d, t);
                final on = selected != null && Fmt.sameDay(d, selected!);
                final disabled = blockPast && past;
                final dots = dotsFor?.call(d) ?? const <Color>[];
                return Semantics(
                  button: !disabled,
                  selected: on,
                  label: '${d.day} ${Fmt.months[d.month - 1]}${isToday ? ', today' : ''}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: disabled ? null : () => onSelect(d),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: on ? accent : (isToday ? AppColors.stone : const Color(0xFFE9E5DC)),
                          width: on ? 2 : (isToday ? 1.5 : 1),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$n',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                              color: disabled ? const Color(0xFFB5AFA2) : (past ? AppColors.faint : AppColors.carbon),
                            ),
                          ),
                          if (dots.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final c in dots.take(3))
                                  Container(
                                    width: 5,
                                    height: 5,
                                    margin: const EdgeInsets.symmetric(horizontal: 1),
                                    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ],
    );
  }
}
