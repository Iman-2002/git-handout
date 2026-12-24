import '../model/friendship.dart';
import '../../../identity/domain/valueobjects/user_id.dart';

abstract interface class FriendshipRepository {
  Future<void> save(
    Friendship friendship,
  );

  Future<bool> existsFriendship(
    UserId user1Id,
    UserId user2Id,
  );
}