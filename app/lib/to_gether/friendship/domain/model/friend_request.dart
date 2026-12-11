import '../../../identity/domain/model/User_Identity.dart';
import '../valueobjects/request_id.dart';
import 'enums/request_status.dart';

class FriendRequest {
  final RequestId id;

  final User senderId;
  final User receiverId;

  RequestStatus status;

  FriendRequest({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
  });

  factory FriendRequest.create({
    required User senderId,
    required User receiverId,
  }) {
    return FriendRequest(
      id: RequestId.generate(),
      senderId: senderId,
      receiverId: receiverId,
      status: RequestStatus.pending,
    );
  }

  void accept() {
    status = RequestStatus.accepted;
  }

  void decline() {
    status = RequestStatus.declined;
  }
}