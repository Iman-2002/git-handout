// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// ignore_for_file: type=lint
// dart format width=80

part of 'todo_application_service.dart';

// **************************************************************************
// AopGenerator
// **************************************************************************

class TodoApplicationServiceAopProxy implements TodoApplicationService {
  TodoApplicationServiceAopProxy(this._target, {AopHooks? hooks})
    : _localHooks = hooks;

  final TodoApplicationService _target;
  final AopHooks? _localHooks;

  @override
  TodoRepository get todoRepository => _target.todoRepository;

  @override
  FriendshipLookupPort get friendshipLookupPort => _target.friendshipLookupPort;

  @override
  Future<Todo> createTodo({
    required String title,
    required String description,
    required DateTime dueDate,
    required UserId creatorId,
  }) => _target.createTodo(
    title: title,
    description: description,
    dueDate: dueDate,
    creatorId: creatorId,
  );

  @override
  Future<Todo?> findTodo(TodoId id) {
    const annotation = Aop(
      before: true,
      after: true,
      onError: true,
      tag: 'monitoring',
    );
    final context = AopContext(
      target: _target,
      className: 'TodoApplicationService',
      methodName: 'findTodo',
      annotation: annotation,
      positionalArguments: <dynamic>[id],
      namedArguments: const <String, dynamic>{},
    );
    return runAsyncWithAop<Todo?>(
      context: context,
      localHooks: _localHooks,
      invoke: () => _target.findTodo(id),
    );
  }
  // Proxy for: Future<Todo?> findTodo(TodoId id)

  @override
  Future<void> updateTodo(Todo todo) => _target.updateTodo(todo);

  @override
  Future<void> deleteTodo(TodoId id) => _target.deleteTodo(id);

  @override
  Future<void> inviteParticipant({
    required TodoId todoId,
    required UserId inviterId,
    required UserId inviteeId,
  }) => _target.inviteParticipant(
    todoId: todoId,
    inviterId: inviterId,
    inviteeId: inviteeId,
  );

  @override
  Future<void> acceptInvitation({
    required TodoId todoId,
    required UserId userId,
  }) => _target.acceptInvitation(todoId: todoId, userId: userId);

  @override
  Future<void> declineInvitation({
    required TodoId todoId,
    required UserId userId,
  }) => _target.declineInvitation(todoId: todoId, userId: userId);

  @override
  Future<void> completeTodo({required TodoId todoId, required UserId userId}) =>
      _target.completeTodo(todoId: todoId, userId: userId);
}

bool
_$flutterAopInitialized_lib_to_gether_todo_application_todo_application_service_dart =
    false;
bool
_$flutterAopEnsureInitialized_lib_to_gether_todo_application_todo_application_service_dart() {
  if (_$flutterAopInitialized_lib_to_gether_todo_application_todo_application_service_dart) {
    return true;
  }
  _$flutterAopInitialized_lib_to_gether_todo_application_todo_application_service_dart =
      true;
  final proxyRegistry = AopProxyRegistry.instance;
  proxyRegistry.register<TodoApplicationService>(
    (TodoApplicationService target, {AopHooks? hooks}) =>
        TodoApplicationServiceAopProxy(target, hooks: hooks),
  );
  return true;
}

@pragma('vm:entry-point', 'flutter_aop_bootstrap')
final bool
_$flutterAopBootstrap_lib_to_gether_todo_application_todo_application_service_dart =
    AopBootstrapper.instance.register(
      _$flutterAopEnsureInitialized_lib_to_gether_todo_application_todo_application_service_dart,
    );
void
flutterAopBootstraplib_to_gether_todo_application_todo_application_service_dart() {
  // ignore: unused_local_variable
  final bool _ =
      _$flutterAopBootstrap_lib_to_gether_todo_application_todo_application_service_dart;
}
