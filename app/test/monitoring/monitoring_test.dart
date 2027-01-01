
import 'package:flutter_test/flutter_test.dart';
import 'package:to_gether/flutter_aop_bootstrap.g.dart';
import 'package:flutter_aop/flutter_aop.dart';
import 'package:to_gether/to_gether/shared/infrastructure/monitoring/monotoring_aspect.dart';
import 'package:to_gether/to_gether/todo/application/todo_application_service.dart';
import 'package:to_gether/to_gether/todo/domain/valueobjects/todo_id.dart';
import 'package:to_gether/to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';
import 'package:to_gether/to_gether/friendship/infrastructure/repositories/inmemory_friendship_repo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    runFlutterAopBootstrap();
    MonitoringAspect.register();
  });

  test('Performance monitoring for finding a todo', () async {
    final todoRepository = InMemoryTodoRepository();
    final friendshipRepository = InMemoryFriendshipRepository();

    final todoService = aopWrap(
      TodoApplicationService(
        todoRepository: todoRepository,
        friendshipLookupPort: friendshipRepository,
      ),
    );

    final result = await todoService.findTodo(
      TodoId.generate(),
    );

    expect(result, isNull);
  });
}