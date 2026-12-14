import '../../domain/model/notification.dart';
import '../../domain/repositories/notification_repo.dart';
import '../../domain/valueobjects/notification_id.dart';

import '../../../identity/domain/valueobjects/user_id.dart';

class InMemoryNotificationRepository
    implements NotificationRepository {

  final Map<NotificationId, Notification>
      _notifications = {};

  @override
  Future<void> save(
    Notification notification,
  ) async {
    _notifications[notification.id] =
        notification;
  }

  @override
  Future<Notification?> findById(
    NotificationId id,
  ) async {
    return _notifications[id];
  }

  @override
  Future<List<Notification>>
      searchNotification(
          UserId userId) async {
    return _notifications.values
        .where(
          (notification) =>
              notification.userId ==
              userId,
        )
        .toList();
  }
}