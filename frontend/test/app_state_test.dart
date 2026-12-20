import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/models/models.dart';
import 'package:to_gether/state/app_state.dart';

void main() {
  group('Core rule: a shared ToDo is only done when everyone is done', () {
    test('"Each does their own": done after the last remaining person checks it', () {
      final state = AppState();
      final homework = state.todoById('homework')!;
      expect(homework.isCompleted, isFalse);
      state.toggleMine(homework);
      expect(homework.isCompleted, isTrue);
    });

    test('People who left are not counted any more', () {
      final state = AppState();
      final math = state.todoById('math')!; // Aleyna left, Alex is done
      expect(math.totalUnits, 2);
      state.toggleMine(math);
      expect(math.isCompleted, isTrue);
    });

    test('"Split into parts": an orphaned part blocks completion until taken over', () {
      final state = AppState();
      final lab = state.todoById('lab')!;
      final mine = lab.parts.firstWhere((p) => p.assigneeId == 'me');
      state.togglePart(lab, mine);
      expect(lab.isCompleted, isFalse, reason: 'Measurements has no owner yet');

      final orphan = lab.parts.firstWhere((p) => p.isOrphan);
      state.takeOverPart(orphan);
      state.togglePart(lab, orphan);
      expect(lab.isCompleted, isTrue);
    });
  });

  group('Colour conflict', () {
    test('A friend with my colour gets the first free colour – only in my view', () {
      final colors = displayColorsFor(
        me: PersonalColor.majorelle,
        myId: 'tim',
        people: {'alex': PersonalColor.majorelle, 'aleyna': PersonalColor.golden},
      );
      expect(colors['tim'], PersonalColor.majorelle.color);
      expect(colors['aleyna'], PersonalColor.golden.color);
      expect(colors['alex'], isNot(PersonalColor.majorelle.color));
    });
  });

  group('Friends', () {
    test('Removing a friend withdraws open invitations', () {
      final state = AppState();
      final alex = state.friends.firstWhere((f) => f.id == 'alex');
      expect(state.requests.any((r) => r.fromId == 'alex'), isTrue);
      state.removeFriend(alex);
      expect(state.requests.any((r) => r.fromId == 'alex'), isFalse);
    });
  });
}
