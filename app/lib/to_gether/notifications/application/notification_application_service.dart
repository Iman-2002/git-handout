import '../domain/model/enums/notification_type.dart';
import '../domain/model/notification.dart';
import '../domain/repositories/notification_repo.dart';

import '../../identity/domain/valueobjects/user_id.dart';

class NotificationApplicationService {
  final NotificationRepository repository;

  NotificationApplicationService(
    this.repository,
  );

  Future<void>
      handleFriendshipRequestSent({
    required UserId receiverId,
    required String senderName,
  }) async {
    final notification =
        Notification.create(
      userId: receiverId,
      type:
          NotificationType.friendRequestSent,
      message:
          '$senderName hat dir eine Freundschaftsanfrage gesendet.',
    );

    await repository.save(
      notification,
    );
  }

  Future<void>
      handleFriendshipRequestAccepted({
    required UserId receiverId,
    required String username,
  }) async {
    final notification =
        Notification.create(
      userId: receiverId,
      type: NotificationType
          .friendRequestAccepted,
      message:
          '$username hat deine Freundschaftsanfrage angenommen.',
    );

    await repository.save(
      notification,
    );
  }

  Future<void> handleTodoAssigned({
    required UserId receiverId,
    required String todoTitle,
  }) async {
    final notification =
        Notification.create(
      userId: receiverId,
      type:
          NotificationType.todoAssigned,
      message:
          'Dir wurde die Aufgabe "$todoTitle" zugewiesen.',
    );

    await repository.save(
      notification,
    );
  }

  Future<void> handleTodoCompleted({
    required UserId receiverId,
    required String todoTitle,
  }) async {
    final notification =
        Notification.create(
      userId: receiverId,
      type:
          NotificationType.todoCompleted,
      message:
          'Die Aufgabe "$todoTitle" wurde abgeschlossen.',
    );

    await repository.save(
      notification,
    );
  }
}