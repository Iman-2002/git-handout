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

    test('Teilnehmer kann eingeladen werden', () {
      todo.inviteParticipant(friendId);

      expect(todo.participants, hasLength(2));

      expect(
        todo.participants.any(
          (p) => p.userId == friendId,
        ),
        isTrue,
      );
    });

    test('Neue Einladung ist zunächst ausstehend', () {
      todo.inviteParticipant(friendId);

      final participant = todo.participants.firstWhere(
        (p) => p.userId == friendId,
      );

      expect(
        participant.invitationStatus,
        InvitationStatus.pending,
      );
    });

    test('Doppelte Einladung wird verhindert', () {
      todo.inviteParticipant(friendId);

      expect(
        () => todo.inviteParticipant(friendId),
        throwsException,
      );
    });

    test('Einladung kann angenommen werden', () {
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