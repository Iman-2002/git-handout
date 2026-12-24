import '../domain/valueobjects/user_id.dart';
import '../domain/valueobjects/event_id.dart';

class UserRegistered {
  final EventId eventId;

  final UserId userId;

  final String username;
  final String email;

  final DateTime occurredAt;

  UserRegistered({
    required this.userId,
    required this.username,
    required this.email,
  })  : eventId = EventId.create(),
        occurredAt = DateTime.now();
}