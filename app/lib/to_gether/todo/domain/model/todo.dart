import '../model/enums/todo_status.dart';
import '../valueobjects/repetition.dart';
import 'participant.dart';
import '../valueobjects/todo_id.dart';

class Todo {
  //final String id;
  final TodoId id;
  final String ownerId;

  String title;
  String? description;
  final DateTime dueDate;

  TodoStatus status;

  Repetition? repetition;

  final List<Participant> participants;

  Todo({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.dueDate,
    this.description,
    this.status = TodoStatus.open,
    this.repetition,
    this.participants = const [],
  });
}