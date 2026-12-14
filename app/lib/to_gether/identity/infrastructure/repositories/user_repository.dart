import '../../domain/valueobjects/user_id.dart';
import '../../domain/model/user.dart';

abstract interface class UserRepository {
  Future<void> save(User user);

  Future<User?> findById(UserId id);

  Future<User?> findByEmailOrUsername(
    String usernameOrEmail,
  );
}