import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/domain/ports/friendship_lookup_port.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';
import 'package:to_gether/to_gether/todo/application/todo_application_service.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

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

      ownerId = UserId.create();
      friendId = UserId.create();

      todo = Todo.create(
        ownerId: ownerId,
        title: 'Einkaufen',
        dueDate: DateTime.now().add(
          const Duration(days: 1),
        ),
      );

      await repository.add(todo);
    });

    test('Nicht befreundeter Benutzer darf nicht eingeladen werden',
        () async {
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

    test('Nur Eigentümer darf Teilnehmer einladen', () async {
      final otherUserId = UserId.create();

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