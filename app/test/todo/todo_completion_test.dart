import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/todo_status.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';

void main() {
  group('Todo Completion', () {
    late Todo todo;
    late UserId ownerId;
    late UserId friendId;

    setUp(() {
      ownerId = UserId.fromFirebaseAuth('uid-todo-completion-owner-1');
      friendId = UserId.fromFirebaseAuth('uid-todo-completion-friend-1');

      todo = Todo.create(
        ownerId: ownerId,
        title: 'Shopping',
        dueDate: DateTime.now().add(
          const Duration(days: 1),
        ),
      );
    });

    test('Participant can complete their task', () {
      todo.inviteParticipant(friendId);
      todo.acceptInvitation(friendId);

      todo.completeForParticipant(friendId);

      final participant = todo.participants.firstWhere(
        (p) => p.userId == friendId,
      );

      expect(
        participant.participantStatus,
        TodoStatus.completed,
      );
    });

    test('Todo remains open while an accepted participant is incomplete', () {
      todo.inviteParticipant(friendId);
      todo.acceptInvitation(friendId);

      todo.completeForParticipant(ownerId);

      expect(todo.status, TodoStatus.open);
    });

    test('Todo is completed when all accepted participants finish', () {
      todo.inviteParticipant(friendId);
      todo.acceptInvitation(friendId);

      todo.completeForParticipant(ownerId);
      todo.completeForParticipant(friendId);

      expect(todo.status, TodoStatus.completed);
    });

    test('Pending invitations do not block completion', () {
      todo.inviteParticipant(friendId);

      todo.completeForParticipant(ownerId);

      expect(todo.status, TodoStatus.completed);
    });
  });
}
