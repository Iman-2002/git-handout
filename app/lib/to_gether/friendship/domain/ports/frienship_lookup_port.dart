import '../../../identity/domain/valueobjects/user_id.dart';

abstract interface class FriendshipLookupPort {
  Future<bool> areFriends(
    UserId user1Id,
    UserId user2Id,
  );
}