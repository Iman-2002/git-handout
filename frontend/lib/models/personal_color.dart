import 'package:flutter/material.dart';

/// The colour every user picks when registering.
///
/// Domain note: this is a value object of the user (only these four values
/// are allowed). Re-colouring a friend who has the same colour as you is pure
/// display logic, see [displayColorsFor].
enum PersonalColor {
  majorelle('Majorelle', Color(0xFF574AE2)),
  strawberry('Strawberry', Color(0xFFFF0035)),
  golden('Golden', Color(0xFFF0A202)),
  moss('Moss', Color(0xFF77B851));

  const PersonalColor(this.label, this.color);

  final String label;
  final Color color;
}

/// Returns the colour to show for each person **from my point of view**.
///
/// 1. I always keep my own colour.
/// 2. A friend is only re-coloured if they have my colour (or a colour that is
///    already shown for someone else in this list); they get the first free one.
/// 3. Colour is never the only hint – the UI always shows name or initial too.
Map<String, Color> displayColorsFor({
  required PersonalColor me,
  required String myId,
  required Map<String, PersonalColor> people,
}) {
  final result = <String, Color>{myId: me.color};
  final used = <PersonalColor>{me};
  final pending = <String>[];

  for (final entry in people.entries) {
    if (entry.key == myId) continue;
    if (used.contains(entry.value)) {
      pending.add(entry.key);
    } else {
      used.add(entry.value);
      result[entry.key] = entry.value.color;
    }
  }
  for (final id in pending) {
    final free = PersonalColor.values.where((c) => !used.contains(c));
    final pick = free.isEmpty ? people[id]! : free.first;
    used.add(pick);
    result[id] = pick.color;
  }
  return result;
}
