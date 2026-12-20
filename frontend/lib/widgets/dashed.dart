import 'dart:ui';

import 'package:flutter/material.dart';

/// Paints a dashed rounded-rectangle border (used for "nobody is on it",
/// people who left and empty states).
class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({required this.color, this.radius = 16, this.strokeWidth = 1.5, this.dash = 5, this.gap = 4});

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(inset, inset, size.width - strokeWidth, size.height - strokeWidth);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.color != color || old.radius != radius || old.strokeWidth != strokeWidth;
}

/// A box with a dashed border.
class DashedBox extends StatelessWidget {
  const DashedBox({super.key, required this.child, this.radius = 16, this.padding = const EdgeInsets.all(16), this.color = const Color(0xFF948D7D), this.background});

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DashedBorderPainter(color: color, radius: radius),
      child: Container(
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(radius)),
        padding: padding,
        child: child,
      ),
    );
  }
}
