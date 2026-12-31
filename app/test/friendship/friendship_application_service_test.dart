import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/friendship/application/friendship_application_service.dart';
import 'package:to_gether/to_gether/friendship/domain/model/enums/request_status.dart';
import 'package:to_gether/to_gether/friendship/infrastructure/repositories/inmemory_friend_request_repo.dart';
import 'package:to_gether/to_gether/friendship/infrastructure/repositories/inmemory_friendship_repo.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/friendship/domain/model/friendship.dart';

// Projektimports entsprechend deiner Ordnerstruktur ergänzen.

void main() {
  group('FriendshipApplicationService', () {
    late InMemoryFriendRequestRepository requestRepository;
    late InMemoryFriendshipRepository friendshipRepository;
    late FriendshipApplicationService service;

    setUp(() {
      requestRepository = InMemoryFriendRequestRepository();
      friendshipRepository = InMemoryFriendshipRepository();

      service = FriendshipApplicationService(
        requestRepository: requestRepository,
        friendshipRepository: friendshipRepository,
      );
    });

    test('Valid friend request is saved', () async {
      final senderId = UserId.create();
      final receiverId = UserId.create();

      await service.sendRequest(
        senderId: senderId,
        receiverId: receiverId,
      );

      final requests =
          await requestRepository.findOpenRequestsForUser(
        receiverId,
      );

      expect(requests, hasLength(1));
      expect(requests.first.senderId, senderId);
      expect(requests.first.status, RequestStatus.pending);
    });

    test('User cannot send a request to themselves', () async {
      final userId = UserId.create();

      await expectLater(
        service.sendRequest(
          senderId: userId,
          receiverId: userId,
        ),
        throwsStateError,
      );

      final requests =
          await requestRepository.findOpenRequestsForUser(userId);

      expect(requests, isEmpty);
    });

    test('Duplicate open friend request is prevented', () async {
      final senderId = UserId.create();
      final receiverId = UserId.create();

      await service.sendRequest(
        senderId: senderId,
        receiverId: receiverId,
      );

      await expectLater(
        service.sendRequest(
          senderId: senderId,
          receiverId: receiverId,
        ),
        throwsStateError,
      );

      final requests =
          await requestRepository.findOpenRequestsForUser(receiverId);

      expect(requests, hasLength(1));
    });

    test('Mutual open request is prevented', () async {
      final senderId = UserId.create();
      final receiverId = UserId.create();

      await service.sendRequest(
        senderId: senderId,
        receiverId: receiverId,
      );

      await expectLater(
        service.sendRequest(
          senderId: receiverId,
          receiverId: senderId,
        ),
        throwsStateError,
      );
    });

    test('Already friends cannot send a request', () async {
      final user1Id = UserId.create();
      final user2Id = UserId.create();

      await friendshipRepository.save(
        Friendship.create(
          user1Id: user1Id,
          user2Id: user2Id,
        ),
      );

      await expectLater(
        service.sendRequest(
          senderId: user1Id,
          receiverId: user2Id,
        ),
        throwsStateError,
      );

      final requests =
          await requestRepository.findOpenRequestsForUser(user2Id);

      expect(requests, isEmpty);
    });
  });
}