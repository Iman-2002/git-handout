import 'package:flutter/material.dart';

/// Small date/time helpers (English UI, no intl package needed).
class Fmt {
  Fmt._();

  static const weekdaysShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const weekdaysLong = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const weekdaysMini = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  static const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String monthShort(int month) => months[month - 1].substring(0, 3);

  /// "Wed, 25 Nov"
  static String shortDate(DateTime d) => '${weekdaysShort[d.weekday - 1]}, ${d.day} ${monthShort(d.month)}';

  /// "Wednesday, 25 Nov"
  static String longDate(DateTime d) => '${weekdaysLong[d.weekday - 1]}, ${d.day} ${monthShort(d.month)}';

  /// "November 2026"
  static String monthYear(DateTime d) => '${months[d.month - 1]} ${d.year}';

  static String two(int v) => v.toString().padLeft(2, '0');

  /// "18:00"
  static String time(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';

  static String clock(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

  static bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// "To-day", "To-morrow" or "Fri, 27 Nov" – the To- wordplay.
  static String dayHeading(DateTime day, DateTime today) {
    final t = DateTime(today.year, today.month, today.day);
    if (sameDay(day, t)) return 'To-day';
    if (sameDay(day, t.add(const Duration(days: 1)))) return 'To-morrow';
    return shortDate(day);
  }
}
