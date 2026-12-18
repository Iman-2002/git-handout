import '../model/enums/invitation_status.dart';
import '../model/enums/todo_status.dart';
import '../../../identity/domain/valueobjects/user_id.dart';

class Participant {
  //final String id;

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
    invitationStatus = InvitationStatus.accepted;
  }

  void decline() {
    invitationStatus = InvitationStatus.declined;
  }
  
  void complete() {
  participantStatus = TodoStatus.completed;
}
}