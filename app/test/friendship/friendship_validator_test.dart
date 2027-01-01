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

    test('Valid friend request generates no errors', () {
      final errors = FriendshipValidator.validateRequest(
        senderId: senderId,
        receiverId: receiverId,
        alreadyFriends: false,
        requestAlreadyExists: false,
      );

      expect(errors, isEmpty);
    });

    test('Friend request to oneself is detected', () {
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

    test('Already existing friendship is detected', () {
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

    test('Duplicate friend request is detected', () {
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

    test('Open request can be edited', () {
      final errors = FriendshipValidator.validateStatusChange(
        currentStatus: RequestStatus.pending,
      );

      expect(errors, isEmpty);
    });

    test('Accepted request cannot be edited again', () {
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

    test('Declined request cannot be edited again', () {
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

    test('Accepted request cannot be accepted again', () {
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
