import '../model/enums/todo_status.dart';
import '../valueobjects/repetition.dart';
import 'participant.dart';

class Todo {
  final String id;
  final String ownerId;

  String title;
  String? description;

  TodoStatus status;

  Repetition? repetition;

  final List<Participant> participants;

  Todo({
    required this.id,
    required this.ownerId,
    required this.title,
    this.description,
    this.status = TodoStatus.open,
    this.repetition,
    this.participants = const [],
  });
}