import '../model/friend_request.dart';
import '../valueobjects/friendship_request_id.dart';
import '../../../identity/domain/valueobjects/user_id.dart';

abstract interface class FriendRequestRepository {
  Future<void> save(FriendRequest request);

  Future<FriendRequest?> findById(
    RequestId id,
  );

  Future<List<FriendRequest>>
      findOpenRequestsForUser(
    UserId userId,
  );

  Future<bool> existsPendingRequest(
  UserId senderId,
  UserId receiverId,
  );
  
}