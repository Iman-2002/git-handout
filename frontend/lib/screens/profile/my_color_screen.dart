import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/buttons.dart';
import '../../widgets/layout.dart';
import '../../widgets/people.dart';

/// Four colour swatches (registration + "My color").
class ColorSwatchRow extends StatelessWidget {
  const ColorSwatchRow({super.key, required this.selected, required this.onPick, this.withNames = false});

  final PersonalColor selected;
  final ValueChanged<PersonalColor> onPick;
  final bool withNames;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final c in PersonalColor.values)
        Semantics(
          button: true,
          selected: c == selected,
          label: c.label,
          child: Material(
            color: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(withNames ? 16 : 18),
              side: BorderSide(color: c == selected ? AppColors.carbon : AppColors.stone, width: c == selected ? 2.5 : 1.5),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(withNames ? 16 : 18),
              onTap: () => onPick(c),
              child: SizedBox(
                height: 64,
                child: withNames
                    ? Row(
                        children: [
                          const SizedBox(width: 14),
                          Container(width: 28, height: 28, decoration: BoxDecoration(color: c.color, shape: BoxShape.circle)),
                          const SizedBox(width: 12),
                          Text(c.label, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600)),
                        ],
                      )
                    : Center(child: Container(width: 30, height: 30, decoration: BoxDecoration(color: c.color, shape: BoxShape.circle))),
              ),
            ),
          ),
        ),
    ];

    return GridView.count(
      crossAxisCount: withNames ? 2 : 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: withNames ? 10 : 12,
      childAspectRatio: withNames ? 2.5 : 1.15,
      children: tiles,
    );
  }
}

class MyColorScreen extends StatefulWidget {
  const MyColorScreen({super.key});

  @override
  State<MyColorScreen> createState() => _MyColorScreenState();
}

class _MyColorScreenState extends State<MyColorScreen> {
  late PersonalColor _picked = context.read<AppState>().me.color;

  @override
  Widget build(BuildContext context) {
    final c = _picked.color;
    return Theme(
      // Preview the new colour on this screen before saving.
      data: Theme.of(context).copyWith(colorScheme: Theme.of(context).colorScheme.copyWith(primary: c)),
      child: Builder(
        builder: (context) => FormPage(
          title: 'My color',
          subtitle: 'Your friends see it next to your name and on every ToDo you finish.',
          bottom: [
            AppButton.primary(
              label: 'Save color',
              onPressed: () {
                context.read<AppState>().setColor(_picked);
                Navigator.of(context).pop();
              },
            ),
          ],
          children: [
            ColorSwatchRow(selected: _picked, withNames: true, onPick: (p) => setState(() => _picked = p)),
            const SizedBox(height: 24),
            Text('Preview', style: AppText.label),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      TogetherCheckbox(checked: true, color: c, size: 28, semanticLabel: 'Preview checkbox'),
                      const SizedBox(width: 12),
                      Expanded(child: Text('Homework', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600))),
                      PersonAvatar(initial: context.read<AppState>().me.initial, color: c, size: 34),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SegmentBar(segments: [PersonalColor.strawberry.color, c, null], height: 6),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'If a friend has the same color, they\'ll see you in a different one. Your name is always shown too.',
              style: AppText.hint.copyWith(height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
