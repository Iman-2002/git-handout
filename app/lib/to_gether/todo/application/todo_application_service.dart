import '../domain/repositories/todo_repository.dart';
import '../domain/ports/friendship_lookup_port.dart';
import '../domain/model/todo.dart';
import '../../identity/domain/valueobjects/user_id.dart';
import '../domain/valueobjects/todo_id.dart';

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
    required String description,
    required DateTime dueDate,
    required UserId creatorId,
  }) async {
  final todo = Todo.create(
    title: title,
    description: description,
    dueDate: dueDate,
    ownerId: creatorId,
  );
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

  final areFriends =
      await friendshipLookupPort
          .areFriends(
    inviterId,
    inviteeId,
  );

  if (!areFriends) {
    throw Exception(
      'Nur Freunde dürfen eingeladen werden.',
    );
  }

  final todo =
      await todoRepository.findById(
    todoId,
  );

  if (todo == null) {
    throw Exception(
      'Todo nicht gefunden.',
    );
  }

  todo.inviteParticipant(
    inviteeId,
  );

  await todoRepository.update(todo);
  }

  Future<void> acceptInvitation({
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

    todo.acceptInvitation(userId);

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