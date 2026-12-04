import '../../domain/model/todo.dart';
import 'todo_repository.dart';

class InMemoryTodoRepository implements TodoRepository {
  final Map<String, Todo> _todos = {};

  @override
  Future<void> add(Todo todo) async {
    _todos[todo.id] = todo;
  }

  @override
  Future<Todo?> findById(String id) async {
    return _todos[id];
  }

  @override
  Future<void> remove(String id) async {
    _todos.remove(id);
  }
}