// infrastructure/repositories/firebase_user_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../identity/domain/model/user.dart';
import '../../../identity/domain/repositories/user_repository.dart';

class FirebaseUserRepository implements UserRepository {
  final FirebaseFirestore firestore;

  FirebaseUserRepository(this.firestore);

  @override
  Future<void> save(User user) async {
    if (user.id.trim().isEmpty) {
      throw ArgumentError('User-ID (Firebase UID) darf nicht leer sein.');
    }

    await firestore.collection('users').doc(user.id).set({
      'uid': user.id,
      'email': user.email.trim().toLowerCase(),
      'username': user.username.trim(),
    }, SetOptions(merge: true));
  }

  @override
  Future<User?> findById(String id) async {
    final doc = await firestore.collection('users').doc(id).get();
    if (!doc.exists || doc.data() == null) {
      return null;
    }

    final data = doc.data()!;
    return User.fromMap(
      id: doc.id,
      email: (data['email'] ?? '') as String,
      username: (data['username'] ?? '') as String,
    );
  }

  @override
  Future<User?> findByUsername(String username) async {
    final query = await firestore
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      return null;
    }

    final doc = query.docs.first;
    final data = doc.data();
    return User.fromMap(
      id: doc.id,
      email: (data['email'] ?? '') as String,
      username: (data['username'] ?? '') as String,
    );
  }

  @override
  Future<User?> findByEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final query = await firestore
        .collection('users')
        .where('email', isEqualTo: normalizedEmail)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      return null;
    }

    final doc = query.docs.first;
    final data = doc.data();
    return User.fromMap(
      id: doc.id,
      email: (data['email'] ?? '') as String,
      username: (data['username'] ?? '') as String,
    );
  }

  @override
  Future<void> deleteById(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Benutzer-ID darf nicht leer sein.');
    }
    await firestore.collection('users').doc(id).delete();
  }
}
