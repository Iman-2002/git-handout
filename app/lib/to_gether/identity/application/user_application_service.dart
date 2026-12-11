import '../domain/model/User_Identity.dart';
import '../infrastructure/repositories/user_repository.dart';

class UserApplicationService {
  final UserRepository repository;

  UserApplicationService(this.repository);

  Future<User> register({
    required String username,
    required String email,
    required String passwordHash,
  }) async {
    final existing =
        await repository.findByEmailOrUsername(
      email,
    );

    if (existing != null) {
      throw Exception("Benutzer existiert bereits");
    }

    final user = User.register(
      username: username,
      email: email,
      passwordHash: passwordHash,
    );

    await repository.save(user);

    return user;
  }
}