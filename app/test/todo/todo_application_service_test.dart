import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/todo/application/todo_application_service.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/domain/ports/friendship_lookup_port.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';

class FakeFriendshipLookupPort implements FriendshipLookupPort {
  final bool areUsersFriends;

  FakeFriendshipLookupPort(this.areUsersFriends);

  @override
  Future<bool> areFriends(
    UserId userId1,
    UserId userId2,
  ) async {
    return areUsersFriends;
  }
}

void main() {
  group('Todo Invitation Permissions', () {
    late InMemoryTodoRepository repository;
    late UserId ownerId;
    late UserId friendId;
    late Todo todo;

    setUp(() async {
      repository = InMemoryTodoRepository();

      ownerId = UserId.fromFirebaseAuth('uid-todo-owner-1');
      friendId = UserId.fromFirebaseAuth('uid-todo-friend-1');

      todo = Todo.create(
        ownerId: ownerId,
        title: 'Einkaufen',
        dueDate: DateTime.now().add(
          const Duration(days: 1),
        ),
      );

      await repository.add(todo);
    });

    test('User can invite only a user who is their friend', () async {
      final service = TodoApplicationService(
        todoRepository: repository,
        friendshipLookupPort: FakeFriendshipLookupPort(false),
      );

      await expectLater(
        service.inviteParticipant(
          todoId: todo.id,
          inviterId: ownerId,
          inviteeId: friendId,
        ),
        throwsStateError,
      );

      expect(todo.participants, hasLength(1));
    });

    test('Only owner can invite participants', () async {
      final otherUserId = UserId.fromFirebaseAuth('uid-todo-other-1');

      final service = TodoApplicationService(
        todoRepository: repository,
        friendshipLookupPort: FakeFriendshipLookupPort(true),
      );

      await expectLater(
        service.inviteParticipant(
          todoId: todo.id,
          inviterId: otherUserId,
          inviteeId: friendId,
        ),
        throwsStateError,
      );

      expect(todo.participants, hasLength(1));
    });
  });
}
