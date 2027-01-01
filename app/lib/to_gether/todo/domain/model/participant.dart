import '../model/enums/invitation_status.dart';
import '../model/enums/todo_status.dart';
import '../../../identity/domain/valueobjects/user_id.dart';

class Participant {

  final UserId userId;

  TodoStatus participantStatus;

  InvitationStatus invitationStatus;

  Participant({
    //required this.id,
    required this.userId,
    this.participantStatus = TodoStatus.open,
    this.invitationStatus = InvitationStatus.pending,
  });

  void accept() {
    if (invitationStatus != InvitationStatus.pending) {
      throw StateError(
        'Only pending invitations can be accepted.',
      );
    }
    invitationStatus = InvitationStatus.accepted;
  }

  void decline() {
    if (invitationStatus != InvitationStatus.pending) {
      throw StateError(
        'Only pending invitations can be declined.',
      );
    }
    invitationStatus = InvitationStatus.declined;
  }
  
  void complete() {
    if (invitationStatus != InvitationStatus.accepted) {
      throw StateError(
        'Only participants with accepted invitations can complete a todo.',
      );
    }
  participantStatus = TodoStatus.completed;
  }
}