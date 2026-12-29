import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import '../valueobjects/friendship_request_id.dart';
import 'enums/request_status.dart';
import '../validators/friendship_validator.dart';

class FriendRequest {
  final RequestId id;

  final UserId senderId;
  final UserId receiverId;

  RequestStatus status;

  FriendRequest({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
  });

  factory FriendRequest.create({
    required UserId senderId,
    required UserId receiverId,
  }) {
    return FriendRequest(
      id: RequestId.generate(),
      senderId: senderId,
      receiverId: receiverId,
      status: RequestStatus.pending,
    );
  }

  void accept() {
    final errors = FriendshipValidator.validateStatusChange(
    currentStatus: status,
    );

    if (errors.isNotEmpty) {
      throw StateError(
        'Freundschaftsanfrage kann nicht angenommen werden: $errors',
      );
    }

    status = RequestStatus.accepted;
  }

  void decline() {
    final errors = FriendshipValidator.validateStatusChange(
    currentStatus: status,
    );

    if (errors.isNotEmpty) {
      throw StateError(
        'Freundschaftsanfrage kann nicht abgelehnt werden: $errors',
      );
    }

    status = RequestStatus.declined;
    }
}