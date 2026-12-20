import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/buttons.dart';
import '../../widgets/people.dart';

/// List of friends with checkboxes (used when creating and when inviting).
class FriendPicker extends StatelessWidget {
  const FriendPicker({super.key, required this.selected, required this.onToggle, this.exclude = const {}});

  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final Set<String> exclude;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final friends = state.friends.where((f) => !exclude.contains(f.id)).toList();
    final colors = state.colorsFor(friends.map((f) => f.id));
    if (friends.isEmpty) {
      return Text('All your friends are already in.', style: GoogleFonts.outfit(fontSize: 14, color: AppColors.muted));
    }
    return Column(
      children: [
        for (final f in friends)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: selected.contains(f.id) ? const Color(0xFFBDB8AC) : AppColors.dust, width: 1.5),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onToggle(f.id),
                child: SizedBox(
                  height: 50,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        const SizedBox(width: 8),
                        PersonAvatar(initial: f.initial, color: colors[f.id] ?? f.color.color, size: 32),
                        const SizedBox(width: 12),
                        Expanded(child: Text(f.name, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w500))),
                        TogetherCheckbox(
                          checked: selected.contains(f.id),
                          color: selected.contains(f.id) ? state.accent : AppColors.stone,
                          size: 26,
                          semanticLabel: 'Invite ${f.name}',
                          onTap: () => onToggle(f.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Each does their own" vs. "Split into parts".
class KindPicker extends StatelessWidget {
  const KindPicker({super.key, required this.value, required this.onChanged, this.withHints = false});

  final TodoKind value;
  final ValueChanged<TodoKind> onChanged;
  final bool withHints;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ChoiceTile(
                label: 'Each does their own',
                subtitle: withHints ? 'Done when all of you checked it.' : null,
                selected: value == TodoKind.each,
                onTap: () => onChanged(TodoKind.each),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceTile(
                label: 'Split into parts',
                subtitle: withHints ? 'Each friend gets a part.' : null,
                selected: value == TodoKind.split,
                onTap: () => onChanged(TodoKind.split),
              ),
            ),
          ],
        ),
        if (!withHints) ...[
          const SizedBox(height: 6),
          Text(
            value == TodoKind.split
                ? 'Each of you gets a part. Done when all parts are checked.'
                : 'Done to-gether when everyone has checked it.',
            style: GoogleFonts.outfit(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

/// Repeat chips (None / Daily / Weekly / Monthly).
class RepeatPicker extends StatelessWidget {
  const RepeatPicker({super.key, required this.value, required this.onChanged});

  final Repeat value;
  final ValueChanged<Repeat> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < Repeat.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: ChoiceTile(
              label: Repeat.values[i].label,
              height: 42,
              selected: value == Repeat.values[i],
              onTap: () => onChanged(Repeat.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}
