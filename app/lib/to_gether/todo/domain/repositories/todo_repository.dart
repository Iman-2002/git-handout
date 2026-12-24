import '../model/todo.dart';
import '../valueobjects/todo_id.dart';

abstract interface class TodoRepository {
  Future<void> add(Todo todo);

  Future<Todo?> findById(TodoId id);

  Future<void> remove(TodoId id);

  Future<void> update(Todo todo);
}