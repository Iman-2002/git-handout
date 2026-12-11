import 'package:uuid/uuid.dart';

import '../../../shared/domain/valueobjects/entity_id.dart';

class UserId extends EntityId {
  UserId(super.value);

  factory UserId.create() {
    return UserId(const Uuid().v4());
  }
}