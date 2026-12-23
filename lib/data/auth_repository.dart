import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final auth = FirebaseAuth.instance;
  final users = FirebaseFirestore.instance.collection('users');

  // Firebase password accounts require an email identifier.
  String email(String phone) => '$phone@vrecargo.invalid';

  Future<void> register(String name, String phone, String password) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email(phone),
      password: password,
    );
    final user = result.user!;
    try {
      await users.doc(user.uid).set({
        'name': name,
        'phone': phone,
        'role': 'user',
      });
    } catch (_) {
      await user.delete();
      rethrow;
    }
  }

  Future<void> login(String phone, String password) async {
    await auth.signInWithEmailAndPassword(
      email: email(phone),
      password: password,
    );
  }

  Future<String> readRole() async {
    final doc = await users.doc(auth.currentUser!.uid).get();
    final role = doc.data()?['role'];
    if (role != 'admin' && role != 'user') throw StateError('Missing role');
    return role as String;
  }
}
