import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_aop/flutter_aop.dart';
import '../to_gether/friendship/infrastructure/repositories/inmemory_friendship_repo.dart';
import '../to_gether/todo/infrastructure/repositories/inmemory_todo_repository.dart';
import '../to_gether/todo/application/todo_application_service.dart';
import '../to_gether/identity/application/user_application_service.dart';
import '../to_gether/identity/infrastructure/repositories/firebase_user_repository.dart';

class AppDependencies {
  final todoRepository = InMemoryTodoRepository();

  final friendshipRepository = InMemoryFriendshipRepository();

  late final todoService = aopWrap(
    TodoApplicationService(
      todoRepository: todoRepository,
      friendshipLookupPort: friendshipRepository,
    ),
  );

  late final userRepository = FirebaseUserRepository(
    FirebaseFirestore.instance,
  );

  late final userService = UserApplicationService(userRepository);
}
