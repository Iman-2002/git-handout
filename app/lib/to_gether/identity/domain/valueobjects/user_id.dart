import '../../../shared/domain/valueobjects/entity_id.dart';

class UserId extends EntityId {
  UserId(super.value);

  factory UserId.fromFirebaseAuth(String uid) {
    final trimmed = uid.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Firebase UID darf nicht leer sein.');
    }
    return UserId(trimmed);
  }
}
