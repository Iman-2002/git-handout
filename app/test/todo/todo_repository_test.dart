import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/to_gether/identity/domain/valueobjects/user_id.dart';
import 'package:to_gether/to_gether/todo/domain/model/todo.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';

void main() {
  group('Todo Save', () {
    test('Todo can be saved', () async {
      final ownerId = UserId.fromFirebaseAuth('uid-todo-save-owner-1');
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
