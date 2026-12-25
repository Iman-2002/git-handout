import '../domain/repositories/friend_request_repo.dart';
import '../domain/repositories/friendship_repo.dart';
import '../../identity/domain/valueobjects/user_id.dart';
import '../domain/model/friend_request.dart';
import '../domain/validators/friendship_validator.dart';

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
    // 1. Bestehende Freundschaft prüfen
    final alreadyFriends =
        await friendshipRepository.existsFriendship(
      senderId,
      receiverId,
    );

    // 2. Bestehende offene Anfrage prüfen
    final requestAlreadyExists =
        await requestRepository.existsPendingRequest(
      senderId,
      receiverId,
    );

    // 3. Geschäftsregeln validieren
    final errors = FriendshipValidator.validateRequest(
      senderId: senderId,
      receiverId: receiverId,
      alreadyFriends: alreadyFriends,
      requestAlreadyExists: requestAlreadyExists,
    );

    if (errors.isNotEmpty) {
      throw StateError(
        'Freundschaftsanfrage ungültig: $errors',
      );
    }

    // 4. Freundschaftsanfrage erstellen
    final request = FriendRequest.create(
      senderId: senderId,
      receiverId: receiverId,
    );

    // 5. Anfrage speichern
    await requestRepository.save(request);
    }

}