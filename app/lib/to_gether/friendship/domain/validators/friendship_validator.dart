import '../../../identity/domain/valueobjects/user_id.dart';

import '../model/enums/request_status.dart';
import '../errors/friendship_validation_error.dart';

class FriendshipValidator {
  static List<FriendshipValidationError> validateRequest({
    required UserId senderId,
    required UserId receiverId,
    required bool alreadyFriends,
    required bool requestAlreadyExists,
  }) {
    final errors = <FriendshipValidationError>[];

    if (senderId == receiverId) {
      errors.add(
        FriendshipValidationError.cannotRequestYourself,
      );
    }

    if (alreadyFriends) {
      errors.add(
        FriendshipValidationError.alreadyFriends,
      );
    }

    if (requestAlreadyExists) {
      errors.add(
        FriendshipValidationError.requestAlreadyExists,
      );
    }

    return errors;
  }

  static List<FriendshipValidationError> validateStatusChange({
    required RequestStatus currentStatus,
  }) {
    if (currentStatus != RequestStatus.pending) {
      return [
        FriendshipValidationError.requestNotPending,
      ];
    }

    return [];
  }
}