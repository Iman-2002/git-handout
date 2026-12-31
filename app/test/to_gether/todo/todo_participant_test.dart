import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/todo/domain/model/participant.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/invitation_status.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/todo_status.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

void main() {
  group('Participant', () {
    late Participant participant;

    setUp(() {
      participant = Participant(
        userId: UserId.create(),
      );
    });

    test('Neuer Teilnehmer ist zunächst eingeladen', () {
      expect(
        participant.invitationStatus,
        InvitationStatus.pending,
      );

      expect(
        participant.participantStatus,
        TodoStatus.open,
      );
    });

    test('Ausstehende Einladung kann angenommen werden', () {
      participant.accept();

      expect(
        participant.invitationStatus,
        InvitationStatus.accepted,
      );
    });

    test('Ausstehende Einladung kann abgelehnt werden', () {
      participant.decline();

      expect(
        participant.invitationStatus,
        InvitationStatus.declined,
      );
    });

    test('Abgelehnte Einladung kann nicht angenommen werden', () {
      participant.decline();

      expect(
        () => participant.accept(),
        throwsStateError,
      );
    });

    test('Angenommene Einladung kann nicht abgelehnt werden', () {
      participant.accept();

      expect(
        () => participant.decline(),
        throwsStateError,
      );
    });

    test('Akzeptierter Teilnehmer kann Todo abschließen', () {
      participant.accept();
      participant.complete();

      expect(
        participant.participantStatus,
        TodoStatus.completed,
      );
    });

    test('Teilnehmer mit ausstehender Einladung darf nicht abschließen', () {
      expect(
        () => participant.complete(),
        throwsStateError,
      );
    });

    test('Teilnehmer mit abgelehnter Einladung darf nicht abschließen', () {
      participant.decline();

      expect(
        () => participant.complete(),
        throwsStateError,
      );
    });
  });
}