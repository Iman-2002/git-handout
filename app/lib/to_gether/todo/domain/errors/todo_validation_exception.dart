import '../errors/todo_validation_error.dart';

class TodoValidationException implements Exception {
  final List<TodoValidationError> errors;

  TodoValidationException(this.errors);

  @override
  String toString() =>
      'TodoValidationException: $errors';
}