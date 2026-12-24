import 'package:uuid/uuid.dart';

import '../../../shared/domain/valueobjects/entity_id.dart';

class FriendshipId extends EntityId {
  FriendshipId(super.value);

  factory FriendshipId.generate() {
    return FriendshipId(const Uuid().v4());
  }
}