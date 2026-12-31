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
        'Nur ausstehende Einladungen können angenommen werden.',
      );
    }
    invitationStatus = InvitationStatus.accepted;
  }

  void decline() {
    if (invitationStatus != InvitationStatus.pending) {
      throw StateError(
        'Nur ausstehende Einladungen können abgelehnt werden.',
      );
    }
    invitationStatus = InvitationStatus.declined;
  }
  
  void complete() {
    if (invitationStatus != InvitationStatus.accepted) {
      throw StateError(
        'Nur Teilnehmer mit angenommener Einladung dürfen ein Todo abschließen.',
      );
    }
  participantStatus = TodoStatus.completed;
  }
}