import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

enum _Kind { primary, secondary, danger }

/// Outline buttons – colour only on the border, never as a fill.
class AppButton extends StatelessWidget {
  const AppButton.primary({super.key, required this.label, required this.onPressed, this.height = 56, this.icon})
      : _kind = _Kind.primary;
  const AppButton.secondary({super.key, required this.label, required this.onPressed, this.height = 52, this.icon})
      : _kind = _Kind.secondary;
  const AppButton.danger({super.key, required this.label, required this.onPressed, this.height = 52, this.icon})
      : _kind = _Kind.danger;

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final IconData? icon;
  final _Kind _kind;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final enabled = onPressed != null;
    final (Color border, double width, Color fg, FontWeight weight) = switch (_kind) {
      _Kind.primary => (enabled ? accent : AppColors.dust, 2.0, enabled ? AppColors.carbon : AppColors.faint, FontWeight.w600),
      _Kind.secondary => (AppColors.stone, 1.5, AppColors.carbon, FontWeight.w500),
      _Kind.danger => (enabled ? AppColors.danger : AppColors.dust, 2.0, enabled ? AppColors.danger : AppColors.faint, FontWeight.w600),
    };

    return SizedBox(
      height: height,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: _kind == _Kind.secondary ? Colors.transparent : AppColors.white,
          foregroundColor: fg,
          side: BorderSide(color: border, width: width),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(height >= 56 ? 16 : 14)),
          textStyle: GoogleFonts.outfit(fontSize: height >= 56 ? 17 : 16, fontWeight: weight),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}

/// Plain text button (e.g. "Cancel", "Leave this ToDo").
class QuietButton extends StatelessWidget {
  const QuietButton({super.key, required this.label, required this.onPressed, this.danger = false});

  final String label;
  final VoidCallback? onPressed;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: danger ? AppColors.danger : AppColors.muted,
          textStyle: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w500),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Selectable chip: accent outline when selected, stone otherwise.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({super.key, required this.label, required this.selected, required this.onTap, this.height = 44, this.subtitle});

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? accent : AppColors.stone, width: selected ? 2 : 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: subtitle == null ? 0 : 10),
            alignment: subtitle == null ? Alignment.center : Alignment.centerLeft,
            child: subtitle == null
                ? Text(label,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(fontSize: 14, fontWeight: selected ? FontWeight.w600 : FontWeight.w500))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label, style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(subtitle!, style: GoogleFonts.outfit(fontSize: 12, height: 1.35, color: AppColors.muted)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Round icon button with ≥44px touch target.
class IconTap extends StatelessWidget {
  const IconTap({super.key, required this.icon, required this.onTap, required this.tooltip, this.color = AppColors.carbon, this.size = 24});

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon, size: size, color: color),
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: EdgeInsets.zero,
    );
  }
}
