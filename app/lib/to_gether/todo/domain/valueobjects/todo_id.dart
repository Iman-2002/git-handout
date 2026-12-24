import 'package:uuid/uuid.dart';

import '../../../shared/domain/valueobjects/entity_id.dart';

class TodoId extends EntityId {
  TodoId(super.value);

  factory TodoId.generate() {
    return TodoId(const Uuid().v4());
  }
}