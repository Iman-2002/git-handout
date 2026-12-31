import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';

void main() {
  group('Todo Save', () {

    test('Todo kann gespeichert werden', () async {
      final ownerId = UserId.create();
      final repository = InMemoryTodoRepository();
      final todo = Todo.create(
        ownerId: ownerId,
        title: 'Milch kaufen',
        dueDate: DateTime.now().add(const Duration(days: 1)),
      );
      await repository.add(todo);
      final loadedTodo = await repository.findById(todo.id);
      expect(loadedTodo, isNotNull);
      expect(loadedTodo!.title, 'Milch kaufen');
    });


  });
}