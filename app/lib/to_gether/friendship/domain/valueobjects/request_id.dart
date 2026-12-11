import 'package:uuid/uuid.dart';

import '../../../shared/domain/valueobjects/entity_id.dart';

class RequestId extends EntityId {
  RequestId(super.value);

  factory RequestId.generate() {
    return RequestId(const Uuid().v4());
  }
}