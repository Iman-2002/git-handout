import '../../../identity/domain/valueobjects/user_id.dart';

import 'enums/notification_type.dart';
import '../valueobjects/notification_id.dart';

class Notification {
  final NotificationId id;

  final UserId userId;

  final NotificationType type;

  final String message;

  final DateTime createdAt;

  bool isRead;

  Notification({
    required this.id,
    required this.userId,
    required this.type,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });

  factory Notification.create({
    required UserId userId,
    required NotificationType type,
    required String message,
  }) {
    return Notification(
      id: NotificationId.generate(),
      userId: userId,
      type: type,
      message: message,
      createdAt: DateTime.now(),
      isRead: false,
    );
  }

  void markAsRead() {
    isRead = true;
  }

  void dismiss() {
    isRead = true;
  }
}