import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import '../../domain/valueobjects/friendship_id.dart';
import '../../domain/model/friendship.dart';
import '../../domain/repositories/friendship_repo.dart';
import '../../../todo/domain/ports/friendship_lookup_port.dart';

class InMemoryFriendshipRepository
    implements FriendshipRepository,
        FriendshipLookupPort {

  final Map<FriendshipId, Friendship>
      _friendships = {};

  @override
  Future<void> save(
    Friendship friendship,
  ) async {
    _friendships[friendship.id] =
        friendship;
  }

  @override
  Future<bool> existsFriendship(
    UserId user1Id,
    UserId user2Id,
  ) async {
    return _friendships.values.any(
      (friendship) =>
          (friendship.user1Id == user1Id &&
              friendship.user2Id ==
                  user2Id) ||
          (friendship.user1Id == user2Id &&
              friendship.user2Id ==
                  user1Id),
    );
  }

  @override
  Future<bool> areFriends(
    UserId user1Id,
    UserId user2Id,
  ) async {
    return existsFriendship(
      user1Id,
      user2Id,
    );
  }
}