import '../model/enums/todo_status.dart';
import '../valueobjects/repetition.dart';
import 'participant.dart';
import '../valueobjects/todo_id.dart';
import '../../../identity/domain/valueobjects/user_id.dart';
import '../model/enums/invitation_status.dart';

class Todo {
  final TodoId id;
  final UserId ownerId;

  String title;
  String? description;

  final DateTime dueDate;

  TodoStatus status;

  Repetition? repetition;

  final List<Participant> participants;

  Todo({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.dueDate,
    this.description,
    this.status = TodoStatus.open,
    this.repetition,
    List<Participant>? participants,
  }) : participants = participants ?? [];

  factory Todo.create({
    required String title,
    String? description,
    required DateTime dueDate,
    required UserId ownerId,
  }) {
    return Todo(
      id: TodoId.generate(),
      ownerId: ownerId,
      title: title,
      description: description,
      dueDate: dueDate,
      participants: [
        Participant(
          userId: ownerId,
          invitationStatus:
              InvitationStatus.accepted,
        ),
      ],
    );
  }

  void rename(String title) {
    this.title = title;
  }

  void changeDescription(String? description) {
    this.description = description;
  }

  void completeForParticipant(
  UserId userId,
  ) {
  final participant =
      participants.firstWhere(
    (p) => p.userId == userId,
  );

  participant.complete();

  // Überprüfen, ob alle Teilnehmer das Todo abgeschlossen haben, die das ToDo akzeptiert haben
  final allCompleted = participants
      .where(
        (p) => p.invitationStatus == InvitationStatus.accepted,
      )
      .every(
        (p) => p.participantStatus == TodoStatus.completed,
      );

  if (allCompleted) {
    status = TodoStatus.completed;
  }
}

  void reopen() {
    status = TodoStatus.open;
  }

  void inviteParticipant(UserId userId) {
    final alreadyExists = participants.any(
      (participant) =>
          participant.userId == userId,
    );

    if (alreadyExists) {
      throw Exception(
        'Benutzer bereits eingeladen',
      );
    }

    participants.add(
      Participant(
        //id: userId,
        userId: userId,
      ),
    );
  }

  void removeParticipant(
    UserId userId,
  ) {
    participants.removeWhere(
      (participant) =>
          participant.userId == userId,
    );
  }

  void acceptInvitation(
  UserId userId,
  ) {
  final participant =
      participants.firstWhere(
    (participant) =>
        participant.userId == userId,
    );

  participant.accept();
  }
  
  void declineInvitation(
  UserId userId,
  ) {
  final participant =
      participants.firstWhere(
    (participant) =>
        participant.userId == userId,
    );

  participant.decline();
  }

}