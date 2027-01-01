import 'package:flutter_test/flutter_test.dart';

import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/notifications/domain/model/notification.dart';
import 'package:to_gether/to_gether/notifications/domain/model/enums/notification_type.dart';
import 'package:to_gether/to_gether/notifications/infrastructure/repositories/inmemory_notification_repo.dart';

void main() {
  group('InMemoryNotificationRepository', () {
    late InMemoryNotificationRepository repository;
    late UserId user1Id;
    late UserId user2Id;

    setUp(() {
      repository = InMemoryNotificationRepository();
      user1Id = UserId.fromFirebaseAuth('uid-notif-user-1');
      user2Id = UserId.fromFirebaseAuth('uid-notif-user-2');
    });

    test('Notification can be saved and found', () async {
      final notification = Notification.create(
        userId: user1Id,
        type: NotificationType.todoAssigned,
        message: 'Neue Aufgabe',
      );

      await repository.save(notification);

      final result = await repository.findById(notification.id);

      expect(result, isNotNull);
      expect(result!.id, notification.id);
      expect(result.message, 'Neue Aufgabe');
    });

    test('Only notifications for the specified user are returned',
        () async {
          final notification1 = Notification.create(
            userId: user1Id,
            type: NotificationType.friendRequestSent,
            message: 'Anfrage erhalten',
          );

          final notification2 = Notification.create(
            userId: user2Id,
            type: NotificationType.todoCompleted,
            message: 'Aufgabe abgeschlossen',
          );

          await repository.save(notification1);
          await repository.save(notification2);

          final results = await repository.searchNotification(user1Id);

          expect(results, hasLength(1));
          expect(results.first.userId, user1Id);
    });

    test('User without notifications receives empty list', () async {
      final results = await repository.searchNotification(user1Id);

      expect(results, isEmpty);
    });
  });
}
