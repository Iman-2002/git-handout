sealed class UserLifecycleEvent {
  final String userId;
  final DateTime occurredAt;

  const UserLifecycleEvent({
    required this.userId,
    required this.occurredAt,
  });
}

final class AccountRegistered extends UserLifecycleEvent {
  final String email;
  final String username;

  const AccountRegistered({
    required super.userId,
    required super.occurredAt,
    required this.email,
    required this.username,
  });
}

final class UserSignedIn extends UserLifecycleEvent {
  final String username;

  const UserSignedIn({
    required super.userId,
    required super.occurredAt,
    required this.username,
  });
}

final class UsernameChanged extends UserLifecycleEvent {
  final String oldUsername;
  final String newUsername;

  const UsernameChanged({
    required super.userId,
    required super.occurredAt,
    required this.oldUsername,
    required this.newUsername,
  });
}

final class PasswordChanged extends UserLifecycleEvent {
  const PasswordChanged({
    required super.userId,
    required super.occurredAt,
  });
}

final class EmailChanged extends UserLifecycleEvent {
  final String oldEmail;
  final String newEmail;
  final bool requiresVerification;

  const EmailChanged({
    required super.userId,
    required super.occurredAt,
    required this.oldEmail,
    required this.newEmail,
    this.requiresVerification = true,
  });
}

final class UserSignedOut extends UserLifecycleEvent {
  const UserSignedOut({
    required super.userId,
    required super.occurredAt,
  });
}

final class AccountDeleted extends UserLifecycleEvent {
  const AccountDeleted({
    required super.userId,
    required super.occurredAt,
  });
}
