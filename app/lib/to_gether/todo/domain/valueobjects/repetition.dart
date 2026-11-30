import '../model/enums/repeat_type.dart';

class Repetition {
  final RepeatType type;

  final DateTime endDate;

  const Repetition({
    required this.type,
    required this.endDate,
  });
}