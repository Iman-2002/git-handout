import 'package:uuid/uuid.dart';

import '../../../shared/domain/valueobjects/entity_id.dart';

class EventId extends EntityId {
  EventId(super.value);

  factory EventId.create() {
    return EventId(const Uuid().v4());
  }
}