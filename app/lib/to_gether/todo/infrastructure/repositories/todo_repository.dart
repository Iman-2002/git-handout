import '../../domain/model/todo.dart';
import '../../domain/valueobjects/todo_id.dart';

abstract interface class TodoRepository {
  Future<void> add(Todo todo);

  Future<Todo?> findById(TodoId id);

  Future<void> remove(TodoId id);
}