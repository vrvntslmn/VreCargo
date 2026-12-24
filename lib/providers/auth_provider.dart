import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException;
import 'package:flutter/foundation.dart';

import '../data/firebase/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);
  final AuthRepository _repository;
  String? _role;
  String? _error;
  bool _isLoading = false;

  String get uid => _repository.uid;
  String get name => _repository.name;
  String get phone => _repository.phone;
  String? get role => _role;
  String? get error => _error;
  bool get isLoading => _isLoading;

  Future<void> restore() async {
    if (_repository.isSignedIn) await _run(_repository.readRole);
  }

  Future<void> signIn(String phone, String password) => _run(() async {
    await _repository.signIn(phone, password);
    return _repository.readRole();
  });

  Future<void> register(String name, String phone, String password) =>
      _run(() async {
        await _repository.register(name, phone, password);
        return _repository.readRole();
      });

  Future<void> logout() => _run(() async {
    await _repository.signOut();
    return null;
  });

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> _run(Future<String?> Function() action) async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _role = await action();
    } on FirebaseAuthException catch (e) {
      _error = authErrorMessage(e.code);
    } catch (_) {
      _error = 'Бүртгэл уншиж чадсангүй. Холболтоо шалгана уу.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
