import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this.repo);
  final AuthRepository repo;
  String? role, error;
  bool busy = false;

  Future<void> restore() async {
    if (repo.auth.currentUser != null) await run(() async {});
  }

  Future<void> submit(String phone, String password, {String? name}) => run(
    () => name == null
        ? repo.login(phone, password)
        : repo.register(name, phone, password),
  );

  Future<void> run(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
      role = await repo.readRole();
    } on FirebaseAuthException catch (e) {
      error = switch (e.code) {
        'email-already-in-use' => 'Утасны дугаар бүртгэлтэй байна',
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => 'Утас эсвэл нууц үг буруу байна',
        _ => 'Нэвтрэхэд алдаа гарлаа. Дахин оролдоно уу.',
      };
    } catch (_) {
      error = 'Бүртгэл уншиж чадсангүй. Холболтоо шалгана уу.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await repo.auth.signOut();
    role = null;
    error = null;
    notifyListeners();
  }
}
