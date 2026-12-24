import '../../../identity/domain/valueobjects/user_id.dart';

import '../valueobjects/friendship_id.dart';

class Friendship {
  final FriendshipId id;

  final UserId user1Id;
  final UserId user2Id;

  Friendship({
    required this.id,
    required this.user1Id,
    required this.user2Id,
  });

  factory Friendship.create({
    required UserId user1Id,
    required UserId user2Id,
  }) {
    return Friendship(
      id: FriendshipId.generate(),
      user1Id: user1Id,
      user2Id: user2Id,
          );
  }
}