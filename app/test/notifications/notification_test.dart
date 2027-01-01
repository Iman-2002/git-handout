import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/notifications/domain/model/notification.dart';
import 'package:to_gether/to_gether/notifications/domain/model/enums/notification_type.dart';

void main() {
  group('Notification', () {
    late UserId userId;

    setUp(() {
      userId = UserId.fromFirebaseAuth('uid-notification-user-1');
    });

    test('New notification is unread', () {
      final notification = Notification.create(
        userId: userId,
        type: NotificationType.friendRequestSent,
        message: 'You have received a friend request.',
      );

      expect(notification.id.value, isNotEmpty);
      expect(notification.userId, userId);
      expect(notification.isRead, isFalse);
    });

    test('Notification can be marked as read', () {
      final notification = Notification.create(
        userId: userId,
        type: NotificationType.todoAssigned,
        message: 'You have been assigned a task.',
      );

      notification.markAsRead();

      expect(notification.isRead, isTrue);
    });

    test('Marking as read multiple times remains valid', () {
      final notification = Notification.create(
        userId: userId,
        type: NotificationType.todoCompleted,
        message: 'You have completed a task.',
      );

      notification.markAsRead();
      notification.markAsRead();

      expect(notification.isRead, isTrue);
    });
  });
}
