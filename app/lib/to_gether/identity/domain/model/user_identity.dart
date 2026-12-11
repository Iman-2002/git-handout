import '../valueobjects/user_id.dart';

class User {
  final UserId id;

  String username;
  String email;
  String passwordHash;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
  });

  factory User.register({
    required String username,
    required String email,
    required String passwordHash,
  }) {
    return User(
      id: UserId.create(),
      username: username,
      email: email,
      passwordHash: passwordHash,
    );
  }

  void changeUsername(String value) {
    username = value;
  }

  void changeEmail(String value) {
    email = value;
  }

  void changePassword(String hash) {
    passwordHash = hash;
  }
}