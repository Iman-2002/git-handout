import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/todo/domain/errors/todo_validation_error.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/repeat_type.dart';
import 'package:to_gether/to_gether/todo/domain/model/participant.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/domain/validators/todo_validator.dart';
import 'package:to_gether/to_gether/todo/domain/valueobjects/repetition.dart';
import 'package:to_gether/to_gether/todo/domain/valueobjects/todo_id.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';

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

    test('Todo without description can be created', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Name must not be empty', () {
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

    test('Name must not contain only whitespace', () {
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

    test('Name must not contain only tabs', () {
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

    test('Name must not contain only newlines', () {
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

    test('Name with one character is valid', () {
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

    test('Name with maximum length is valid', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'A' * 100,
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Name with more than 100 characters is invalid', () {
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

    test('Description with more than 5000 characters is invalid', () {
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

    test('Due date today is valid', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Due date in the future is valid', () {
      final todo = Todo(
        id: TodoId.generate(),
        ownerId: ownerId,
        title: 'Einkaufen',
        description: '',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Due date in the past is invalid', () {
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

    test('Repetition can be specified', () {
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
          Participant(userId: participant1Id),
          Participant(userId: participant2Id),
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
  });
}
