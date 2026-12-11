import '../../domain/model/User_Identity.dart';
import 'user_repository.dart';
import '../../domain/valueobjects/user_id.dart';

class InMemoryUserRepository
    implements UserRepository {

  final Map<UserId, User> _users = {};

  @override
  Future<void> save(User user) async {
    _users[user.id] = user;
  }

  @override
  Future<User?> findById(UserId id) async {
    return _users[id];
  }

  @override
  Future<User?> findByEmailOrUsername(
    String usernameOrEmail,
  ) async {
    for (final user in _users.values) {
      if (user.email == usernameOrEmail ||
          user.username == usernameOrEmail) {
        return user;
      }
    }

    return null;
  }
}