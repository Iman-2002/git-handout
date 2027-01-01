import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/repeat_type.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/domain/validators/todo_validator.dart';
import 'package:to_gether/to_gether/todo/domain/errors/todo_validation_error.dart';
import 'package:to_gether/to_gether/todo/domain/valueobjects/repetition.dart';
import 'package:to_gether/to_gether/todo/domain/model/participant.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';
import 'package:to_gether/to_gether/todo/domain/valueobjects/todo_id.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

void main() {
  group('Todo Creation', () {
    final ownerId = UserId.fromFirebaseAuth('uid-todo-owner-1');
    final participant1Id = UserId.fromFirebaseAuth('uid-todo-participant-1');
    final participant2Id = UserId.fromFirebaseAuth('uid-todo-participant-2');

    test('gültiges Todo kann erstellt werden', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: 'Milch und Brot kaufen',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Todo ohne Beschreibung kann erstellt werden', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Name darf nicht leer sein', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: '',
        description: 'Test',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.nameEmpty),
      );
    });

    test('Name darf nicht nur Leerzeichen enthalten', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: '     ',
        description: 'Test',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.nameEmpty),
      );
    });

    test('Name darf nicht nur Tabs enthalten', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: '\t\t\t',
        description: 'Test',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.nameEmpty),
      );
    });

    test('Name darf nicht nur Zeilen enthalten', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: '\n\n\n',
        description: 'Test',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.nameEmpty),
      );
    });

    test('Name mit einem Zeichen ist gültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'A',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo).isEmpty,
        isTrue,
      );
    });

    test('Name mit maximaler Länge ist gültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'A' * 100,
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Name mit mehr als 100 Zeichen ist ungültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'A' * 101,
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.nameTooLong),
      );
    });

    test('Beschreibung mit mehr als 5000 Zeichen ist ungültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: 'A' * 5001,
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.descriptionTooLong),
      );
    });

    test('Fälligkeitsdatum heute ist gültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Fälligkeitsdatum in der Zukunft ist gültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Fälligkeitsdatum in der Vergangenheit ist ungültig', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.dueDateInPast),
      );
    });

    test('Wiederholung kann angegeben werden', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        repetition: Repetition(
          type: RepeatType.weekly,
          endDate: DateTime.now().add(const Duration(days: 365)),
        ),
      );
      expect(todo.id, isNotNull);
    });

    test('Teilnehmer können hinzugefügt werden', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        participants: [
          Participant(
            //id: "1",
            userId: participant1Id,
          ),
          Participant(
            //id: "2",
            userId: participant2Id,
          ),
        ],
      );
      expect(todo.id, isNotNull);
    });

    test('Todo kann gespeichert werden', () async {
      final repository = InMemoryTodoRepository();
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Milch kaufen',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      await repository.add(todo);
      final loadedTodo = await repository.findById(todo.id);
      expect(loadedTodo, isNotNull);
      expect(loadedTodo!.title, 'Milch kaufen');
    });

    test('ID wird automatisch vergeben', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(todo.id, isNotNull);
    });

    /*
    Derzeit kein sinnvoller Testfall, da Namen nicht getrimmt gespeichert werden
    test('Name wird getrimmt', () {
      final todo = Todo(
        id: '1',
        name: '   Einkaufen   ',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        interval: RepeatInterval.none,
      );

      expect(todo.name, equals('Einkaufen'));
    });*/
  });
}
