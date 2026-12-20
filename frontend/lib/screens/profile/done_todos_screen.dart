import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../utils/format.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';

class DoneTodosScreen extends StatelessWidget {
  const DoneTodosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final together = state.history.where((h) => h.withIds.isNotEmpty).length;

    // Group by day, newest first.
    final groups = <DateTime, List<DoneEntry>>{};
    for (final e in state.history) {
      groups.putIfAbsent(DateTime(e.date.year, e.date.month, e.date.day), () => []).add(e);
    }
    final days = groups.keys.toList()..sort((a, b) => b.compareTo(a));

    return FormPage(
      title: 'Done ToDos',
      subtitle: '${state.history.length} done · $together of them to-gether',
      children: [
        for (final d in days) ...[
          SectionLabel(Fmt.dayHeading(d, state.now) == 'To-day' ? 'Today' : _label(d, state.now), padding: const EdgeInsets.only(top: 8, bottom: 8)),
          for (final e in groups[d]!) ...[
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              radius: 16,
              child: Row(
                children: [
                  TogetherCheckbox(checked: true, color: state.accent, size: 26, semanticLabel: '${e.title}, done'),
                  const SizedBox(width: 14),
                  Expanded(child: Text(e.title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500))),
                  DotStack(colors: [for (final id in e.withIds) state.colorOf(id)]),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }

  static String _label(DateTime d, DateTime now) {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    if (Fmt.sameDay(d, yesterday)) return 'Yesterday';
    return Fmt.shortDate(d);
  }
}
