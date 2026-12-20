import 'package:flutter/material.dart';

import 'personal_color.dart';

export 'personal_color.dart';

/// The logged-in user.
class UserProfile {
  UserProfile({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.color,
  });

  final String id;
  String name;
  String username;
  String email;
  PersonalColor color;

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();
}

/// Someone from my friend list (or from the user directory).
class Friend {
  const Friend({
    required this.id,
    required this.name,
    required this.username,
    required this.color,
  });

  final String id;
  final String name;
  final String username;
  final PersonalColor color;

  String get initial => name[0].toUpperCase();
}

/// How a shared ToDo counts as done.
enum TodoKind {
  /// Only me.
  solo,

  /// Everyone does the whole task for themselves (e.g. "Math page 42").
  /// Done when every *remaining* participant has checked it.
  each,

  /// The task is split into parts, each part belongs to one person
  /// (e.g. "Exercise 1, 2, 3"). Done when all parts are checked.
  split,
}

enum Repeat { none, daily, weekly, monthly }

extension RepeatLabel on Repeat {
  String get label => switch (this) {
        Repeat.none => 'None',
        Repeat.daily => 'Daily',
        Repeat.weekly => 'Weekly',
        Repeat.monthly => 'Monthly',
      };
}

/// A person taking part in a ToDo.
class Participant {
  Participant({required this.userId, this.done = false, this.doneAt, this.left = false});

  final String userId;
  bool done;
  DateTime? doneAt;

  /// The person left the ToDo. Kept so the UI can still show it.
  bool left;
}

/// One part of a [TodoKind.split] ToDo.
class TodoPart {
  TodoPart({required this.id, required this.title, this.assigneeId, this.done = false, this.formerAssigneeId});

  final String id;
  final String title;

  /// `null` = nobody is on it (the assignee left).
  String? assigneeId;
  bool done;

  /// Who had this part before leaving – keeps the part readable.
  String? formerAssigneeId;

  bool get isOrphan => assigneeId == null;
}

class Todo {
  Todo({
    required this.id,
    required this.title,
    required this.ownerId,
    required this.date,
    this.note = '',
    this.kind = TodoKind.solo,
    this.due,
    this.repeat = Repeat.none,
    List<Participant>? participants,
    List<TodoPart>? parts,
    this.remindersOn = true,
  })  : participants = participants ?? [],
        parts = parts ?? [];

  final String id;
  String title;
  String note;
  final String ownerId;
  TodoKind kind;
  DateTime date;
  TimeOfDay? due;
  Repeat repeat;
  final List<Participant> participants;
  final List<TodoPart> parts;
  bool remindersOn;

  bool get isShared => kind != TodoKind.solo;

  List<Participant> get activeParticipants => participants.where((p) => !p.left).toList();

  Participant? participantFor(String userId) {
    for (final p in participants) {
      if (p.userId == userId) return p;
    }
    return null;
  }

  /// Core rule of the app.
  bool get isCompleted {
    switch (kind) {
      case TodoKind.split:
        return parts.isNotEmpty && parts.every((p) => p.done);
      case TodoKind.solo:
      case TodoKind.each:
        final active = activeParticipants;
        return active.isNotEmpty && active.every((p) => p.done);
    }
  }

  int get doneUnits => kind == TodoKind.split ? parts.where((p) => p.done).length : activeParticipants.where((p) => p.done).length;

  int get totalUnits => kind == TodoKind.split ? parts.length : activeParticipants.length;

  bool isOverdue(DateTime now) {
    if (due == null) return false;
    final deadline = DateTime(date.year, date.month, date.day, due!.hour, due!.minute);
    return now.isAfter(deadline);
  }
}

enum RequestType { friend, invite }

/// Something in "Activity" that needs an answer.
class ActivityRequest {
  const ActivityRequest({required this.id, required this.type, required this.fromId, this.todo});

  final String id;
  final RequestType type;
  final String fromId;

  /// For invites: the ToDo I'm invited to.
  final Todo? todo;
}

enum ActivityTarget { todo, friends }

/// A past event in "Activity".
class ActivityLog {
  const ActivityLog({
    required this.actorId,
    required this.text,
    required this.ago,
    required this.target,
    this.todoId,
  });

  final String actorId;
  final String text;
  final String ago;
  final ActivityTarget target;
  final String? todoId;
}

/// Relationship to someone found in the friend search.
enum Relation { none, friend, outgoing, incoming }

/// A finished ToDo in the history ("Done ToDos").
class DoneEntry {
  const DoneEntry({required this.title, required this.date, this.withIds = const []});

  final String title;
  final DateTime date;
  final List<String> withIds;
}
