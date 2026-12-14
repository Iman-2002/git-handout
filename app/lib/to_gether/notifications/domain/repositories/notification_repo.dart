import '../model/notification.dart';
import '../valueobjects/notification_id.dart';

import '../../../identity/domain/valueobjects/user_id.dart';

abstract interface class NotificationRepository {
  Future<void> save(
    Notification notification,
  );

  Future<Notification?> findById(
    NotificationId id,
  );

  Future<List<Notification>>
      searchNotification(
    UserId userId,
  );
}