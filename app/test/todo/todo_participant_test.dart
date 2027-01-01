import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/invitation_status.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/todo_status.dart';
import 'package:to_gether/to_gether/todo/domain/model/participant.dart';

void main() {
  group('Participant', () {
    late Participant participant;

    setUp(() {
      participant = Participant(
        userId: UserId.fromFirebaseAuth('uid-participant-1'),
      );
    });

    test('New participant is initially invited', () {
      expect(
        participant.invitationStatus,
        InvitationStatus.pending,
      );

      expect(
        participant.participantStatus,
        TodoStatus.open,
      );
    });

    test('Pending invitation can be accepted', () {
      participant.accept();

      expect(
        participant.invitationStatus,
        InvitationStatus.accepted,
      );
    });

    test('Pending invitation can be declined', () {
      participant.decline();

      expect(
        participant.invitationStatus,
        InvitationStatus.declined,
      );
    });

    test('Declined invitation cannot be accepted', () {
      participant.decline();

      expect(
        () => participant.accept(),
        throwsStateError,
      );
    });

    test('Accepted invitation cannot be declined', () {
      participant.accept();

      expect(
        () => participant.decline(),
        throwsStateError,
      );
    });

    test('Accepted participant can complete the todo', () {
      participant.accept();
      participant.complete();

      expect(
        participant.participantStatus,
        TodoStatus.completed,
      );
    });

    test('Participant with pending invitation cannot complete the todo', () {
      expect(
        () => participant.complete(),
        throwsStateError,
      );
    });

    test('Participant with declined invitation cannot complete the todo', () {
      participant.decline();

      expect(
        () => participant.complete(),
        throwsStateError,
      );
    });
  });
}
