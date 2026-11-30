import '../model/enums/invitation_status.dart';
import '../model/enums/todo_status.dart';

class Participant {
  final String id;

  final String userId;

  TodoStatus participantStatus;

  InvitationStatus invitationStatus;

  Participant({
    required this.id,
    required this.userId,
    this.participantStatus = TodoStatus.open,
    this.invitationStatus = InvitationStatus.pending,
  });
}