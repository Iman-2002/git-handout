import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/invitation_status.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

void main() {
  group('Todo Invitations', () {
    late Todo todo;
    late UserId ownerId;
    late UserId friendId;

    setUp(() {
      ownerId = UserId.create();
      friendId = UserId.create();

      todo = Todo.create(
        ownerId: ownerId,
        title: 'Einkaufen',
        dueDate: DateTime.now().add(
          const Duration(days: 1),
        ),
      );
    });

    test('Participant can be invited', () {
      todo.inviteParticipant(friendId);

      expect(todo.participants, hasLength(2));

      expect(
        todo.participants.any(
          (p) => p.userId == friendId,
        ),
        isTrue,
      );
    });

    test('New invitation is initially pending', () {
      todo.inviteParticipant(friendId);

      final participant = todo.participants.firstWhere(
        (p) => p.userId == friendId,
      );

      expect(
        participant.invitationStatus,
        InvitationStatus.pending,
      );
    });

    test('Duplicate invitation is prevented', () {
      todo.inviteParticipant(friendId);

      expect(
        () => todo.inviteParticipant(friendId),
        throwsException,
      );
    });

    test('Invitation can be accepted', () {
      todo.inviteParticipant(friendId);
      todo.acceptInvitation(friendId);

      final participant = todo.participants.firstWhere(
        (p) => p.userId == friendId,
      );

      expect(
        participant.invitationStatus,
        InvitationStatus.accepted,
      );
    });
  });
}