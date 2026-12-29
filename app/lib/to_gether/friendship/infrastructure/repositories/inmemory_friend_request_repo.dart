import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import '../../domain/valueobjects/friendship_request_id.dart';
import '../../domain/model/friend_request.dart';
import '../../domain/repositories/friend_request_repo.dart';
import '../../domain/model/enums/request_status.dart';

class InMemoryFriendRequestRepository
    implements FriendRequestRepository{

  final Map<RequestId, FriendRequest>
      _requests = {};

  @override
  Future<void> save(
    FriendRequest request,
  ) async {
    _requests[request.id] = request;
  }

  @override
  Future<FriendRequest?> findById(
    RequestId id,
  ) async {
    return _requests[id];
  }

  @override
  Future<List<FriendRequest>>
      findOpenRequestsForUser(
          UserId userId) async {
    return _requests.values
        .where(
          (request) =>
              request.receiverId == userId &&
              request.status ==
                  RequestStatus.pending,
        )
        .toList();
  }

  @override
  Future<bool> existsPendingRequest(
    UserId senderId,
    UserId receiverId,
  ) async {
    return _requests.values.any(
      (request) =>
          request.status == RequestStatus.pending &&
          (
            (request.senderId == senderId &&
                request.receiverId == receiverId) ||
            (request.senderId == receiverId &&
                request.receiverId == senderId)
          ),
    );
  }

}