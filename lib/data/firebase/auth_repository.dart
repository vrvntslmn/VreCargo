import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

String authErrorMessage(String code) => switch (code) {
  'email-already-in-use' => 'Утасны дугаар бүртгэлтэй байна',
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'Утас эсвэл нууц үг буруу байна',
  'network-request-failed' => 'Интернэт холболтоо шалгана уу',
  'too-many-requests' => 'Түр хүлээгээд дахин оролдоно уу',
  _ => 'Нэвтрэхэд алдаа гарлаа. Дахин оролдоно уу.',
};

class AuthRepository {
  AuthRepository(this._auth, FirebaseFirestore db)
    : _users = db.collection('users');
  final FirebaseAuth _auth;
  final CollectionReference<Map<String, dynamic>> _users;

  bool get isSignedIn => _auth.currentUser != null;
  Future<void> signOut() => _auth.signOut();

  // Firebase password accounts require an email identifier.
  String _email(String phone) => '$phone@vrecargo.invalid';

  Future<void> register(String name, String phone, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: _email(phone),
      password: password,
    );
    final user = result.user!;
    try {
      await _users.doc(user.uid).set({
        'name': name,
        'phone': phone,
        'role': 'user',
      });
    } catch (_) {
      await user.delete();
      rethrow;
    }
  }

  Future<void> signIn(String phone, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: _email(phone),
      password: password,
    );
  }

  String get uid => _auth.currentUser!.uid;
  String name = '';
  String phone = '';

  Future<String> readRole() async {
    final doc = await _users.doc(_auth.currentUser!.uid).get();
    final role = doc.data()?['role'];
    if (role != 'admin' && role != 'user') throw StateError('Missing role');
    name = doc.get('name');
    phone = doc.get('phone');
    return role as String;
  }
}
