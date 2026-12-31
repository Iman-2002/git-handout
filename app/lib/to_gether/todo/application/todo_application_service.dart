import '../domain/repositories/todo_repository.dart';
import '../domain/ports/friendship_lookup_port.dart';
import '../domain/model/todo.dart';
import '../../identity/domain/valueobjects/user_id.dart';
import '../domain/valueobjects/todo_id.dart';
import '../domain/validators/todo_validator.dart';
import '../domain/errors/todo_validation_exception.dart';

import 'package:flutter_aop/flutter_aop.dart';
part 'todo_application_service.aop.dart';

class TodoApplicationService {
  final TodoRepository todoRepository;

  final FriendshipLookupPort friendshipLookupPort;

  TodoApplicationService({
    required this.todoRepository,
    required this.friendshipLookupPort,
  });

  Future<Todo> createTodo({
    required String title,
    String? description,
    required DateTime dueDate,
    required UserId creatorId,
  }) async {
  final todo = Todo.create(
    title: title,
    description: description,
    dueDate: dueDate,
    ownerId: creatorId,
  );

  final errors = TodoValidator.validate(todo);
  if (errors.isNotEmpty) {
    throw TodoValidationException(errors);
  }

    await todoRepository.add(todo);
    return todo;
  }

  @Aop(tag: 'monitoring')
  Future<Todo?> findTodo(
  TodoId id,
  ) async {
  return todoRepository.findById(id);
  }

  Future<void> updateTodo(
  Todo todo,
  ) async {
    final errors = TodoValidator.validate(todo);
    if (errors.isNotEmpty) {
      throw TodoValidationException(errors);
    }
  await todoRepository.update(todo);
  }

  Future<void> deleteTodo(
  TodoId id,
  ) async {
  await todoRepository.remove(id);
  }

  Future<void> inviteParticipant({
    required TodoId todoId,
    required UserId inviterId,
    required UserId inviteeId,
  }) async {

    // 1. Todo aus dem Repository laden
    final todo = await todoRepository.findById(todoId);

    if (todo == null) {
      throw StateError(
        'Todo nicht gefunden.',
      );
    }

    // 2. Prüfen, ob der Einladende Eigentümer ist
    if (todo.ownerId != inviterId) {
      throw StateError(
        'Nur der Eigentümer darf Teilnehmer einladen.',
      );
    }

    // 3. Prüfen, ob beide Benutzer befreundet sind
    final areFriends =
        await friendshipLookupPort.areFriends(
      inviterId,
      inviteeId,
    );

    if (!areFriends) {
      throw StateError(
        'Nur Freunde dürfen eingeladen werden.',
      );
    }

    // 4. Teilnehmer einladen
    todo.inviteParticipant(inviteeId);

    // 5. Änderungen speichern
    await todoRepository.update(todo);
  }

  Future<void> declineInvitation({
    required TodoId todoId,
    required UserId userId,
  }) async {

    final todo =
        await todoRepository.findById(
      todoId,
    );

    if (todo == null) {
      throw Exception(
        'Todo nicht gefunden.',
      );
    }

    todo.declineInvitation(userId);

    await todoRepository.update(todo);
  }

  Future<void> completeTodo({
    required TodoId todoId,
    required UserId userId,
  }) async {

    final todo =
        await todoRepository.findById(
      todoId,
    );

    if (todo == null) {
      throw Exception(
        'Todo nicht gefunden.',
      );
    }

    todo.completeForParticipant(
      userId,
    );

    await todoRepository.update(todo);
  }

}