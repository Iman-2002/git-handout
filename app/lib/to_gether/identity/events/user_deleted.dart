import '../domain/valueobjects/user_id.dart';
import '../domain/valueobjects/event_id.dart';

class UserDeleted {
  final EventId eventId;

  final UserId userId;

  final DateTime occurredAt;

  UserDeleted({
    required this.userId,
  })  : eventId = EventId.create(),
        occurredAt = DateTime.now();
}