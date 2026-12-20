import 'package:flutter/material.dart';

import '../models/models.dart';

/// Sample data for the UI prototype. Replace with your backend later.
class SampleData {
  SampleData._();

  /// "Today" in the prototype (matches the design).
  static final today = DateTime(2026, 11, 25, 15, 30);

  static DateTime day(int d, [int month = 11]) => DateTime(2026, month, d);

  static UserProfile me() => UserProfile(
        id: 'me',
        name: 'Tim',
        username: 'tim.k',
        email: 'tim@uni-mail.de',
        color: PersonalColor.majorelle,
      );

  static List<Friend> friends() => const [
        Friend(id: 'alex', name: 'Alex', username: 'alex.r', color: PersonalColor.strawberry),
        Friend(id: 'aleyna', name: 'Aleyna', username: 'aleyna', color: PersonalColor.golden),
        Friend(id: 'ali', name: 'Ali', username: 'ali.y', color: PersonalColor.moss),
        Friend(id: 'jolien', name: 'Jolien', username: 'jolien', color: PersonalColor.majorelle),
      ];

  /// Everybody the app knows (friends + people you can find in the search).
  static List<Friend> directory() => [
        ...friends(),
        const Friend(id: 'mira', name: 'Mira', username: 'mira.s', color: PersonalColor.golden),
        const Friend(id: 'alina', name: 'Alina', username: 'alina.m', color: PersonalColor.golden),
        const Friend(id: 'alicia', name: 'Alicia', username: 'alicia_b', color: PersonalColor.strawberry),
        const Friend(id: 'alim', name: 'Alim', username: 'alim.k', color: PersonalColor.majorelle),
      ];

  static Map<String, Relation> relations() => {
        'alex': Relation.friend,
        'aleyna': Relation.friend,
        'ali': Relation.friend,
        'jolien': Relation.friend,
        'alina': Relation.none,
        'alicia': Relation.incoming,
        'alim': Relation.outgoing,
        'mira': Relation.incoming,
      };

  static List<Todo> todos() => [
        Todo(
          id: 'walk',
          title: 'Walking',
          note: '10,000 steps a day',
          ownerId: 'me',
          date: day(25),
          due: const TimeOfDay(hour: 20, minute: 0),
          repeat: Repeat.daily,
          participants: [Participant(userId: 'me')],
        ),
        Todo(
          id: 'homework',
          title: 'Homework',
          note: 'Physics, exercise sheet 4',
          ownerId: 'alex',
          kind: TodoKind.each,
          date: day(25),
          due: const TimeOfDay(hour: 14, minute: 0),
          participants: [
            Participant(userId: 'alex', done: true, doneAt: DateTime(2026, 11, 25, 9, 12)),
            Participant(userId: 'aleyna', done: true, doneAt: DateTime(2026, 11, 25, 10, 40)),
            Participant(userId: 'me'),
          ],
        ),
        Todo(
          id: 'lab',
          title: 'Lab report',
          note: 'Optics – split into three parts',
          ownerId: 'alex',
          kind: TodoKind.split,
          date: day(25),
          due: const TimeOfDay(hour: 22, minute: 0),
          participants: [
            Participant(userId: 'alex', done: true),
            Participant(userId: 'aleyna', left: true),
            Participant(userId: 'me'),
          ],
          parts: [
            TodoPart(id: 'p1', title: 'Introduction', assigneeId: 'alex', done: true),
            TodoPart(id: 'p2', title: 'Measurements', formerAssigneeId: 'aleyna'),
            TodoPart(id: 'p3', title: 'Discussion', assigneeId: 'me'),
          ],
        ),
        Todo(
          id: 'read',
          title: 'Read 20 pages',
          note: 'Book club',
          ownerId: 'me',
          date: day(25),
          repeat: Repeat.daily,
          participants: [Participant(userId: 'me', done: true)],
        ),
        Todo(
          id: 'math',
          title: 'Math page 42',
          note: 'Everyone hands in their own',
          ownerId: 'alex',
          kind: TodoKind.each,
          date: day(26),
          participants: [
            Participant(userId: 'alex', done: true),
            Participant(userId: 'aleyna', left: true),
            Participant(userId: 'me'),
          ],
        ),
        Todo(
          id: 'gym',
          title: 'Gym session',
          ownerId: 'ali',
          kind: TodoKind.each,
          date: day(26),
          due: const TimeOfDay(hour: 18, minute: 0),
          participants: [Participant(userId: 'ali'), Participant(userId: 'me')],
        ),
      ];

  static List<ActivityRequest> requests() => [
        const ActivityRequest(id: 'r1', type: RequestType.friend, fromId: 'mira'),
        ActivityRequest(
          id: 'r2',
          type: RequestType.invite,
          fromId: 'alex',
          todo: Todo(
            id: 'clean',
            title: 'Clean the kitchen',
            note: 'Flat duties',
            ownerId: 'alex',
            kind: TodoKind.each,
            date: day(27),
            participants: [Participant(userId: 'alex')],
          ),
        ),
      ];

  static List<ActivityLog> log() => const [
        ActivityLog(actorId: 'aleyna', text: 'left Lab report · her part is open', ago: '1h', target: ActivityTarget.todo, todoId: 'lab'),
        ActivityLog(actorId: 'aleyna', text: 'left Math page 42', ago: '1h', target: ActivityTarget.todo, todoId: 'math'),
        ActivityLog(actorId: 'alex', text: 'checked off Homework', ago: '3h', target: ActivityTarget.todo, todoId: 'homework'),
        ActivityLog(actorId: 'ali', text: 'accepted your friend request', ago: '1d', target: ActivityTarget.friends),
      ];

  static List<DoneEntry> history() => [
        DoneEntry(title: 'Gym session', date: day(25), withIds: ['ali']),
        DoneEntry(title: 'Walking', date: day(24)),
        DoneEntry(title: 'Homework', date: day(24), withIds: ['alex', 'aleyna']),
        DoneEntry(title: 'Clean the kitchen', date: day(24), withIds: ['aleyna']),
        DoneEntry(title: 'Walking', date: day(23)),
        DoneEntry(title: 'Lab report', date: day(23), withIds: ['alex', 'ali']),
      ];
}
