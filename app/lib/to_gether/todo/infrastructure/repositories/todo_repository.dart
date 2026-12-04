import '../../domain/model/todo.dart';

abstract interface class TodoRepository {
  Future<void> add(Todo todo);

  Future<Todo?> findById(String id);

  Future<void> remove(String id);
}