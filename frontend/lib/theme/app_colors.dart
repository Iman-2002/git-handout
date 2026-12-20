import 'package:flutter/material.dart';

/// Base palette of To-gether (see the styleguide on the design canvas).
///
/// Rule of thumb: colour is an accent, never a surface. Personal colours only
/// appear as outlines, rings, small dots and progress segments.
class AppColors {
  AppColors._();

  /// Text and icons.
  static const carbon = Color(0xFF252525);

  /// Outlines of things you can interact with (inputs, secondary buttons,
  /// empty checkboxes, chips). 3:1 contrast on [paper].
  static const stone = Color(0xFF948D7D);

  /// Quiet dividers and card borders.
  static const dust = Color(0xFFD9D5CA);

  /// App background.
  static const paper = Color(0xFFF6F4EF);

  static const white = Color(0xFFFFFFFF);

  /// Secondary text (hints, meta info).
  static const muted = Color(0xFF6B675F);

  /// Body text on cards.
  static const body = Color(0xFF4A4740);

  /// Struck-through / finished text.
  static const faint = Color(0xFF8A857A);

  /// Only for destructive actions and overdue deadlines.
  static const danger = Color(0xFFB3002A);

  /// Positive validation ("username is available").
  static const success = Color(0xFF3F6B24);

  /// Dimmed backdrop behind dialogs and sheets.
  static const scrim = Color(0x73252525);
}
