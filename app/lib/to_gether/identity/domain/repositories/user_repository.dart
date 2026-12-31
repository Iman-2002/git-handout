import '../model/user.dart';

abstract interface class UserRepository {
  Future<void> save(User user);
  Future<User?> findById(String id);
  Future<User?> findByUsername(String username);
  Future<User?> findByEmail(String email);
  Future<void> deleteById(String id);
}
