import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/todo/domain/model/enums/repeat_type.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/domain/validators/todo_validator.dart';
import 'package:to_gether/to_gether/todo/domain/errors/todo_validation_error.dart';
import 'package:to_gether/to_gether/todo/domain/valueobjects/repetition.dart';

void main() {
  group('Todo Creation', () {
    test('gültiges Todo kann erstellt werden', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'Einkaufen',
        description: 'Milch und Brot kaufen',
        repetition: Repetition(
          type: RepeatType.weekly,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
      );
      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Todo ohne Beschreibung kann erstellt werden', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'Einkaufen',
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
      );
      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Name darf nicht leer sein', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: '',
        description: 'Test',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
      );
    expect(
      TodoValidator.validate(todo),
      contains(TodoValidationError.nameEmpty),
    );
    });

    test('Name darf nicht nur Leerzeichen enthalten', () {
      final todo = Todo(
          id: '1',
          ownerId: '1',
          title: '     ',
          description: 'Test',
          repetition: Repetition(
            type: RepeatType.none,
            endDate: DateTime.now().add(const Duration(days: 1)),
          ),
      );
    expect(
      TodoValidator.validate(todo),
      contains(TodoValidationError.nameEmpty),
    );
    });

    test('Name darf nicht nur Tabs enthalten', () {
      final todo = Todo(
          id: '1',
          ownerId: '1',
          title: '\t\t\t',
          description: 'Test',
          repetition: Repetition(
            type: RepeatType.none,
            endDate: DateTime.now().add(const Duration(days: 1)),
          ),
      );
    expect(
      TodoValidator.validate(todo),
      contains(TodoValidationError.nameEmpty),
    );
    });

    test('Name darf nicht nur Zeilen enthalten', () {
      final todo = Todo(
          id: '1',
          ownerId: '1',
          title: '\n\n\n',
          description: 'Test',
          repetition: Repetition(
            type: RepeatType.none,
            endDate: DateTime.now().add(const Duration(days: 1)),
          ),
      );
    expect(
      TodoValidator.validate(todo),
      contains(TodoValidationError.nameEmpty),
    );
    });

    test('Name mit einem Zeichen ist gültig', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'A',
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
      );
        expect(
          TodoValidator.validate(todo).isEmpty,
          isTrue,
        );
    });

    test('Name mit maximaler Länge ist gültig', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'A' * 100,
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Name mit mehr als 100 Zeichen ist ungültig', () {
      final todo = Todo(
          id: '1',
          ownerId: '1',
          title: 'A' * 101,
          description: '',
          repetition: Repetition(
            type: RepeatType.none,
            endDate: DateTime.now().add(const Duration(days: 1)),
          ),
      );
    expect(
      TodoValidator.validate(todo),
      contains(TodoValidationError.nameTooLong),
    );
    });

    test('Beschreibung mit mehr als 5000 Zeichen ist ungültig', () {
      final todo = Todo(
          id: '1',
          ownerId: '1',
          title: 'Einkaufen',
          description: 'A' * 5001,
          repetition: Repetition(
            type: RepeatType.none,
            endDate: DateTime.now().add(const Duration(days: 1)),
          ),
      );
    expect(
      TodoValidator.validate(todo),
      contains(TodoValidationError.descriptionTooLong),
    );
    });

    test('Fälligkeitsdatum heute ist gültig', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'Einkaufen',
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now(),
        ),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Fälligkeitsdatum in der Zukunft ist gültig', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'Einkaufen',
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
      );

      expect(TodoValidator.validate(todo).isEmpty, isTrue);
    });

    test('Fälligkeitsdatum in der Vergangenheit ist ungültig', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'Einkaufen',
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      expect(
        TodoValidator.validate(todo),
        contains(TodoValidationError.dueDateInPast),
      );
    });

    // Gerade auch noch nicht sinnvoll, da IDs noch nicht automatisch vergeben werden
    test('ID wird automatisch vergeben', () {
      final todo = Todo(
        id: '1',
        ownerId: '1',
        title: 'Einkaufen',
        description: '',
        repetition: Repetition(
          type: RepeatType.none,
          endDate: DateTime.now().add(const Duration(days: 1)),
        ),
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