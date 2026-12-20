import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import 'dashed.dart';

/// Initial in a coloured ring. Dashed + grey for people who left.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.initial, required this.color, this.size = 40, this.dashed = false, this.strokeWidth = 2});

  final String initial;
  final Color color;
  final double size;
  final bool dashed;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      initial,
      style: GoogleFonts.outfit(
        fontSize: size * 0.4,
        fontWeight: FontWeight.w600,
        color: dashed ? AppColors.faint : AppColors.carbon,
      ),
    );
    if (dashed) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: DashedBorderPainter(color: AppColors.stone, radius: size / 2, strokeWidth: strokeWidth),
          child: Center(child: text),
        ),
      );
    }
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(color: color, width: strokeWidth),
      ),
      child: text,
    );
  }
}

/// One segment per person / part. `null` = not done yet. Dashed = nobody on it.
class SegmentBar extends StatelessWidget {
  const SegmentBar({super.key, required this.segments, this.height = 8, this.dashed = const {}});

  final List<Color?> segments;
  final double height;
  final Set<int> dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < segments.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Expanded(
            child: dashed.contains(i) && segments[i] == null
                ? SizedBox(
                    height: height,
                    child: CustomPaint(painter: DashedBorderPainter(color: AppColors.stone, radius: height / 2, strokeWidth: 1.5)),
                  )
                : Container(
                    height: height,
                    decoration: BoxDecoration(
                      color: segments[i] ?? AppColors.dust,
                      borderRadius: BorderRadius.circular(height / 2),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

/// Square checkbox with outline in the given colour.
class TogetherCheckbox extends StatelessWidget {
  const TogetherCheckbox({
    super.key,
    required this.checked,
    required this.color,
    this.onTap,
    this.size = 30,
    this.dashed = false,
    required this.semanticLabel,
  });

  final bool checked;
  final Color color;
  final VoidCallback? onTap;
  final double size;
  final bool dashed;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final box = SizedBox(
      width: size,
      height: size,
      child: dashed
          ? CustomPaint(painter: DashedBorderPainter(color: AppColors.stone, radius: size * 0.32, strokeWidth: 2))
          : DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(size * 0.32),
                border: Border.all(color: color, width: 2),
              ),
              child: checked ? Icon(Icons.check_rounded, size: size * 0.6, color: AppColors.carbon) : null,
            ),
    );
    return Semantics(
      label: semanticLabel,
      checked: checked,
      button: onTap != null,
      child: onTap == null
          ? box
          : InkResponse(
              onTap: onTap,
              radius: 26,
              child: Padding(padding: const EdgeInsets.all(7), child: box),
            ),
    );
  }
}

/// Small coloured dots for "done with …" (stacked).
class DotStack extends StatelessWidget {
  const DotStack({super.key, required this.colors, this.size = 12});

  final List<Color> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      width: size + (colors.length - 1) * (size - 4),
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < colors.length; i++)
            Positioned(
              left: i * (size - 4),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: colors[i],
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
