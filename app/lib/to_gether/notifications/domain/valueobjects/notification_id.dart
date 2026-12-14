import 'package:uuid/uuid.dart';

import '../../../shared/domain/valueobjects/entity_id.dart';

class NotificationId extends EntityId {
  const NotificationId(super.value);

  factory NotificationId.generate() {
    return NotificationId(
      const Uuid().v4(),
    );
  }
}