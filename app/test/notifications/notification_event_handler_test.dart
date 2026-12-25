import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/notifications/domain/model/enums/notification_type.dart';
import 'package:to_gether/to_gether/notifications/application/notification_event_handler.dart';
import 'package:to_gether/to_gether/notifications/infrastructure/repositories/inmemory_notification_repo.dart';

void main() {
  group('NotificationEventHandler', () {
    late InMemoryNotificationRepository repository;
    late NotificationEventHandler handler;
    late UserId receiverId;

    setUp(() {
      repository = InMemoryNotificationRepository();
      handler = NotificationEventHandler(repository);
      receiverId = UserId.create();
    });

    test('Freundschaftsanfrage erzeugt eine Benachrichtigung', () async {
      await handler.handleFriendshipRequestSent(
        receiverId: receiverId,
        senderName: 'Max',
      );

      final notifications =
          await repository.searchNotification(receiverId);

      expect(notifications, hasLength(1));
      expect(
        notifications.first.type,
        NotificationType.friendRequestSent,
      );
      expect(
        notifications.first.message,
        contains('Max'),
      );
    });

    test('Angenommene Freundschaftsanfrage erzeugt Benachrichtigung',
        () async {
      await handler.handleFriendshipRequestAccepted(
        receiverId: receiverId,
        username: 'Lisa',
      );

      final notifications =
          await repository.searchNotification(receiverId);

      expect(notifications, hasLength(1));
      expect(
        notifications.first.type,
        NotificationType.friendRequestAccepted,
      );
    });

    test('Todo-Zuweisung erzeugt eine Benachrichtigung', () async {
      await handler.handleTodoAssigned(
        receiverId: receiverId,
        todoTitle: 'Einkaufen',
      );

      final notifications =
          await repository.searchNotification(receiverId);

      expect(notifications, hasLength(1));
      expect(
        notifications.first.type,
        NotificationType.todoAssigned,
      );
      expect(
        notifications.first.message,
        contains('Einkaufen'),
      );
    });

    test('Todo-Abschluss erzeugt eine Benachrichtigung', () async {
      await handler.handleTodoCompleted(
        receiverId: receiverId,
        todoTitle: 'Wohnung putzen',
      );

      final notifications =
          await repository.searchNotification(receiverId);

      expect(notifications, hasLength(1));
      expect(
        notifications.first.type,
        NotificationType.todoCompleted,
      );
    });
  });
}