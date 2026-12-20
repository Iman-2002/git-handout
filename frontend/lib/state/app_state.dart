import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/models.dart';

/// Holds everything the prototype shows. All data is in memory.
///
/// Later this class can call your backend (Spring) instead of changing
/// the lists directly – the screens won't need to change.
class AppState extends ChangeNotifier {
  AppState() {
    reset();
  }

  late UserProfile me;
  late List<Friend> friends;
  late List<Friend> directory;
  late Map<String, Relation> relations;
  late List<Todo> todos;
  late List<ActivityRequest> requests;
  late List<ActivityLog> log;
  late List<DoneEntry> history;

  DateTime now = SampleData.today;
  late DateTime selectedDay;

  void reset() {
    me = SampleData.me();
    friends = List.of(SampleData.friends());
    directory = SampleData.directory();
    relations = SampleData.relations();
    todos = SampleData.todos();
    requests = SampleData.requests();
    log = SampleData.log();
    history = SampleData.history();
    selectedDay = DateTime(now.year, now.month, now.day);
    notifyListeners();
  }

  // ---------------------------------------------------------------- people

  Color get accent => me.color.color;

  Friend? personById(String id) {
    for (final f in directory) {
      if (f.id == id) return f;
    }
    return null;
  }

  String nameOf(String id) => id == me.id ? 'You' : (personById(id)?.name ?? id);

  String initialOf(String id) => id == me.id ? me.initial : (personById(id)?.initial ?? '?');

  /// Display colours for everyone in [ids], with the colour-conflict rule.
  Map<String, Color> colorsFor(Iterable<String> ids) {
    final people = <String, PersonalColor>{};
    for (final id in ids) {
      if (id == me.id) continue;
      final p = personById(id);
      if (p != null) people[id] = p.color;
    }
    return displayColorsFor(me: me.color, myId: me.id, people: people);
  }

  Color colorOf(String id) => colorsFor([id])[id] ?? accent;

  int sharedTodosWith(String friendId) =>
      todos.where((t) => t.isShared && t.participants.any((p) => p.userId == friendId && !p.left)).length;

  // ---------------------------------------------------------------- profile

  void setColor(PersonalColor color) {
    me.color = color;
    notifyListeners();
  }

  void updateProfile({String? username, String? email}) {
    if (username != null) me.username = username;
    if (email != null) me.email = email;
    notifyListeners();
  }

  bool isUsernameTaken(String username) {
    final u = username.trim().toLowerCase().replaceFirst('@', '');
    if (u.isEmpty) return false;
    return directory.any((f) => f.username.toLowerCase() == u);
  }

  // ---------------------------------------------------------------- days

  void selectDay(DateTime day) {
    selectedDay = DateTime(day.year, day.month, day.day);
    notifyListeners();
  }

  bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  List<Todo> todosOn(DateTime day) => todos.where((t) => isSameDay(t.date, day)).toList();

  // ---------------------------------------------------------------- todos

  Todo? todoById(String id) {
    for (final t in todos) {
      if (t.id == id) return t;
    }
    return null;
  }

  bool isDoneByMe(Todo t) {
    if (t.kind == TodoKind.split) {
      final mine = t.parts.where((p) => p.assigneeId == me.id);
      return mine.isNotEmpty && mine.every((p) => p.done);
    }
    return t.participantFor(me.id)?.done ?? false;
  }

  /// Checks / unchecks my share of a ToDo.
  void toggleMine(Todo t) {
    if (t.kind == TodoKind.split) {
      final mine = t.parts.where((p) => p.assigneeId == me.id).toList();
      final target = !mine.every((p) => p.done);
      for (final p in mine) {
        p.done = target;
      }
    } else {
      final p = t.participantFor(me.id);
      if (p == null) return;
      p.done = !p.done;
      p.doneAt = p.done ? now : null;
    }
    _recordIfCompleted(t);
    notifyListeners();
  }

  void togglePart(Todo t, TodoPart part) {
    if (part.assigneeId != me.id) return;
    part.done = !part.done;
    _recordIfCompleted(t);
    notifyListeners();
  }

  void takeOverPart(TodoPart part) {
    part.assigneeId = me.id;
    notifyListeners();
  }

  void _recordIfCompleted(Todo t) {
    if (!t.isCompleted) return;
    final others = t.activeParticipants.map((p) => p.userId).where((id) => id != me.id).toList();
    history.insert(0, DoneEntry(title: t.title, date: t.date, withIds: others));
  }

  Todo addTodo({
    required String title,
    required String note,
    required DateTime date,
    TimeOfDay? due,
    required Repeat repeat,
    required List<String> friendIds,
    required TodoKind sharedKind,
  }) {
    final kind = friendIds.isEmpty ? TodoKind.solo : sharedKind;
    final id = 't${DateTime.now().microsecondsSinceEpoch}';
    final everyone = [me.id, ...friendIds];
    final todo = Todo(
      id: id,
      title: title.trim().isEmpty ? 'New ToDo' : title.trim(),
      note: note.trim(),
      ownerId: me.id,
      kind: kind,
      date: date,
      due: due,
      repeat: repeat,
      participants: everyone.map((u) => Participant(userId: u)).toList(),
      parts: kind == TodoKind.split
          ? [for (var i = 0; i < everyone.length; i++) TodoPart(id: '$id-p$i', title: 'Part ${i + 1}', assigneeId: everyone[i])]
          : null,
    );
    todos.add(todo);
    selectedDay = DateTime(date.year, date.month, date.day);
    notifyListeners();
    return todo;
  }

  void updateTodo(Todo t, {String? title, String? note, DateTime? date, TimeOfDay? due, bool clearDue = false, Repeat? repeat}) {
    if (title != null) t.title = title;
    if (note != null) t.note = note;
    if (date != null) t.date = date;
    if (clearDue) {
      t.due = null;
    } else if (due != null) {
      t.due = due;
    }
    if (repeat != null) t.repeat = repeat;
    notifyListeners();
  }

  void inviteToTodo(Todo t, List<String> friendIds, TodoKind kind) {
    if (friendIds.isEmpty) return;
    if (t.kind == TodoKind.solo) t.kind = kind;
    for (final id in friendIds) {
      if (t.participantFor(id) == null) t.participants.add(Participant(userId: id));
    }
    if (t.kind == TodoKind.split && t.parts.isEmpty) {
      final everyone = t.activeParticipants.map((p) => p.userId).toList();
      for (var i = 0; i < everyone.length; i++) {
        t.parts.add(TodoPart(id: '${t.id}-p$i', title: 'Part ${i + 1}', assigneeId: everyone[i]));
      }
    }
    notifyListeners();
  }

  void deleteTodo(Todo t) {
    todos.remove(t);
    notifyListeners();
  }

  /// I leave a shared ToDo. My parts stay visible for the others.
  void leaveTodo(Todo t) {
    t.participantFor(me.id)?.left = true;
    for (final part in t.parts.where((p) => p.assigneeId == me.id)) {
      part
        ..formerAssigneeId = me.id
        ..assigneeId = null;
    }
    todos.remove(t);
    notifyListeners();
  }

  void setReminders(Todo t, bool on) {
    t.remindersOn = on;
    notifyListeners();
  }

  // ---------------------------------------------------------------- friends

  Relation relationTo(String id) => relations[id] ?? Relation.none;

  void sendFriendRequest(String id) {
    relations[id] = Relation.outgoing;
    notifyListeners();
  }

  void cancelFriendRequest(String id) {
    relations[id] = Relation.none;
    notifyListeners();
  }

  void acceptFriend(String id) {
    relations[id] = Relation.friend;
    final p = personById(id);
    if (p != null && !friends.any((f) => f.id == id)) friends.add(p);
    requests.removeWhere((r) => r.type == RequestType.friend && r.fromId == id);
    notifyListeners();
  }

  /// Ending a friendship: open invitations are withdrawn, shared ToDos keep going.
  void removeFriend(Friend f) {
    friends.removeWhere((x) => x.id == f.id);
    relations[f.id] = Relation.none;
    requests.removeWhere((r) => r.fromId == f.id && r.type == RequestType.invite);
    notifyListeners();
  }

  // ---------------------------------------------------------------- activity

  void declineRequest(ActivityRequest r) {
    requests.remove(r);
    if (r.type == RequestType.friend) relations[r.fromId] = Relation.none;
    notifyListeners();
  }

  Todo? acceptInvite(ActivityRequest r) {
    requests.remove(r);
    final t = r.todo;
    if (t == null) return null;
    if (t.participantFor(me.id) == null) t.participants.add(Participant(userId: me.id));
    todos.add(t);
    notifyListeners();
    return t;
  }

  int get openRequests => requests.length;
}
