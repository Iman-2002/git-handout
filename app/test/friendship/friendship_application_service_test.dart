import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/friendship/application/friendship_application_service.dart';
import 'package:to_gether/to_gether/friendship/domain/model/enums/request_status.dart';
import 'package:to_gether/to_gether/friendship/domain/model/friendship.dart';
import 'package:to_gether/to_gether/friendship/infrastructure/repositories/inmemory_friend_request_repo.dart';
import 'package:to_gether/to_gether/friendship/infrastructure/repositories/inmemory_friendship_repo.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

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

    test('Gültige Freundschaftsanfrage wird gespeichert', () async {
      final senderId = UserId.fromFirebaseAuth('uid-sender-1');
      final receiverId = UserId.fromFirebaseAuth('uid-receiver-1');

      await service.sendRequest(
        senderId: senderId,
        receiverId: receiverId,
      );

      final requests = await requestRepository.findOpenRequestsForUser(
        receiverId,
      );

      expect(requests, hasLength(1));
      expect(requests.first.senderId, senderId);
      expect(requests.first.status, RequestStatus.pending);
    });

    test('Benutzer kann sich nicht selbst eine Anfrage senden', () async {
      final userId = UserId.fromFirebaseAuth('uid-user-1');

      await expectLater(
        service.sendRequest(
          senderId: userId,
          receiverId: userId,
        ),
        throwsStateError,
      );

      final requests = await requestRepository.findOpenRequestsForUser(userId);

      expect(requests, isEmpty);
    });

    test('Doppelte offene Freundschaftsanfrage wird verhindert', () async {
      final senderId = UserId.fromFirebaseAuth('uid-sender-2');
      final receiverId = UserId.fromFirebaseAuth('uid-receiver-2');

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

      final requests = await requestRepository.findOpenRequestsForUser(
        receiverId,
      );

      expect(requests, hasLength(1));
    });

    test('Gegenläufige offene Anfrage wird verhindert', () async {
      final senderId = UserId.fromFirebaseAuth('uid-sender-3');
      final receiverId = UserId.fromFirebaseAuth('uid-receiver-3');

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

    test('Bereits befreundete Benutzer können keine Anfrage senden', () async {
      final user1Id = UserId.fromFirebaseAuth('uid-friend-1');
      final user2Id = UserId.fromFirebaseAuth('uid-friend-2');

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

      final requests = await requestRepository.findOpenRequestsForUser(user2Id);

      expect(requests, isEmpty);
    });
  });
}
