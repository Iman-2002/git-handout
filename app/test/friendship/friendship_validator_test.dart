import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

import 'package:to_gether/to_gether/friendship/domain/model/enums/request_status.dart';
import 'package:to_gether/to_gether/friendship/domain/errors/friendship_validation_error.dart';
import 'package:to_gether/to_gether/friendship/domain/validators/friendship_validator.dart';
import 'package:to_gether/to_gether/friendship/domain/model/friend_request.dart';

void main() {
  group('FriendshipValidator', () {
    late UserId senderId;
    late UserId receiverId;

    setUp(() {
      senderId = UserId.fromFirebaseAuth('uid-validator-sender-1');
      receiverId = UserId.fromFirebaseAuth('uid-validator-receiver-1');
    });

    test('Gültige Freundschaftsanfrage erzeugt keine Fehler', () {
      final errors = FriendshipValidator.validateRequest(
        senderId: senderId,
        receiverId: receiverId,
        alreadyFriends: false,
        requestAlreadyExists: false,
      );

      expect(errors, isEmpty);
    });

    test('Freundschaftsanfrage an sich selbst wird erkannt', () {
      final errors = FriendshipValidator.validateRequest(
        senderId: senderId,
        receiverId: senderId,
        alreadyFriends: false,
        requestAlreadyExists: false,
      );

      expect(
        errors,
        contains(
          FriendshipValidationError.cannotRequestYourself,
        ),
      );
    });

    test('Bereits bestehende Freundschaft wird erkannt', () {
      final errors = FriendshipValidator.validateRequest(
        senderId: senderId,
        receiverId: receiverId,
        alreadyFriends: true,
        requestAlreadyExists: false,
      );

      expect(
        errors,
        contains(
          FriendshipValidationError.alreadyFriends,
        ),
      );
    });

    test('Doppelte Freundschaftsanfrage wird erkannt', () {
      final errors = FriendshipValidator.validateRequest(
        senderId: senderId,
        receiverId: receiverId,
        alreadyFriends: false,
        requestAlreadyExists: true,
      );

      expect(
        errors,
        contains(
          FriendshipValidationError.requestAlreadyExists,
        ),
      );
    });

    test('Offene Anfrage darf bearbeitet werden', () {
      final errors = FriendshipValidator.validateStatusChange(
        currentStatus: RequestStatus.pending,
      );

      expect(errors, isEmpty);
    });

    test('Angenommene Anfrage darf nicht erneut bearbeitet werden', () {
      final errors = FriendshipValidator.validateStatusChange(
        currentStatus: RequestStatus.accepted,
      );

      expect(
        errors,
        contains(
          FriendshipValidationError.requestNotPending,
        ),
      );
    });

    test('Abgelehnte Anfrage darf nicht erneut bearbeitet werden', () {
      final errors = FriendshipValidator.validateStatusChange(
        currentStatus: RequestStatus.declined,
      );

      expect(
        errors,
        contains(
          FriendshipValidationError.requestNotPending,
        ),
      );
    });

    test('Angenommene Anfrage darf nicht erneut angenommen werden', () {
      final request = FriendRequest.create(
        senderId: senderId,
        receiverId: receiverId,
      );

      request.accept();

      expect(
        () => request.accept(),
        throwsStateError,
      );
    });

    test('Abgelehnte Anfrage darf nicht angenommen werden', () {
      final request = FriendRequest.create(
        senderId: senderId,
        receiverId: receiverId,
      );

      request.decline();

      expect(
        () => request.accept(),
        throwsStateError,
      );
    });
  });
}
