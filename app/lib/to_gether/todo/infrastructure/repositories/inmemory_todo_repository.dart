import '../../domain/model/todo.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../domain/valueobjects/todo_id.dart';

class InMemoryTodoRepository implements TodoRepository {
  final Map<TodoId, Todo> _todos = {};

  @override
  Future<void> add(Todo todo) async {
    _todos[todo.id] = todo;
  }

  @override
  Future<Todo?> findById(TodoId id) async {
    return _todos[id];
  }

  @override
  Future<void> remove(TodoId id) async {
    _todos.remove(id);
  }

  @override
  Future<void> update(Todo todo) async {
    _todos[todo.id] = todo;
  }
}