import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/firebase/cargo_repository.dart';
import '../data/local/cargo_dao.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';

class CargoProvider extends ChangeNotifier {
  CargoProvider(this._repo, this._dao, this.uid, this.name, this.phone);
  final CargoRepository _repo;
  final CargoDao _dao;
  final String uid, name, phone;
  StreamSubscription<List<Cargo>>? _subscription;
  List<Cargo> _items = [];
  List<Cargo> get items => List.unmodifiable(_items);
  int get total => _items.fold(0, (sum, c) => sum + c.payable);
  bool isLoading = true;
  bool cached = true;
  String? error;
  bool _closed = false;

  Future<void> load() async {
    isLoading = true;
    cached = true;
    error = null;
    notifyListeners();
    await _subscription?.cancel();
    try {
      await _dao.saveUser(uid, name, phone);
      _show(await _dao.getAll(uid));
      if (_closed) return;
      _subscription = _repo
          .watch(uid)
          .asyncMap((list) async {
            await _dao.sync(uid, list);
            return list;
          })
          .listen((list) {
            cached = false;
            _show(list);
          }, onError: _failed);
    } catch (e) {
      _failed(e);
    }
  }

  void _show(List<Cargo> list) {
    if (_closed) return;
    _items = List.of(list)
      ..sort(
        (a, b) => b.history[CargoStatus.registered]!.compareTo(
          a.history[CargoStatus.registered]!,
        ),
      );
    isLoading = false;
    error = null;
    notifyListeners();
  }

  void _failed(Object e) {
    if (_closed) return;
    error = 'Ачааг шинэчилж чадсангүй';
    isLoading = false;
    notifyListeners();
  }

  Future<void> save(String code, String description, {Cargo? old}) =>
      _repo.save(uid, code, description, old: old);
  Future<void> remove(Cargo cargo) => _repo.remove(uid, cargo);

  @override
  void dispose() {
    _closed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
