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

    test('Neue Benachrichtigung ist ungelesen', () {
      final notification = Notification.create(
        userId: userId,
        type: NotificationType.friendRequestSent,
        message: 'Du hast eine Freundschaftsanfrage erhalten.',
      );

      expect(notification.id.value, isNotEmpty);
      expect(notification.userId, userId);
      expect(notification.isRead, isFalse);
    });

    test('Benachrichtigung kann als gelesen markiert werden', () {
      final notification = Notification.create(
        userId: userId,
        type: NotificationType.todoAssigned,
        message: 'Dir wurde eine Aufgabe zugewiesen.',
      );

      notification.markAsRead();

      expect(notification.isRead, isTrue);
    });

    test('Erneutes Markieren als gelesen bleibt gültig', () {
      final notification = Notification.create(
        userId: userId,
        type: NotificationType.todoCompleted,
        message: 'Eine Aufgabe wurde abgeschlossen.',
      );

      notification.markAsRead();
      notification.markAsRead();

      expect(notification.isRead, isTrue);
    });
  });
}
