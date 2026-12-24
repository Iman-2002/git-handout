import '../domain/repositories/friend_request_repo.dart';
import '../domain/repositories/friendship_repo.dart';
import '../../identity/domain/valueobjects/user_id.dart';
import '../domain/model/friend_request.dart';

class FriendshipApplicationService {
  final FriendRequestRepository requestRepository;

  final FriendshipRepository friendshipRepository;

  FriendshipApplicationService({
    required this.requestRepository,
    required this.friendshipRepository,
  });

  Future<void> sendRequest({
    required UserId senderId,
    required UserId receiverId,
  }) async {
    final request = FriendRequest.create(
      senderId: senderId,
      receiverId: receiverId,
    );

    await requestRepository.save(request);
  }
}