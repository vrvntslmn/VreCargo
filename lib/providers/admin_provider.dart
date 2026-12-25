import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/firebase/cargo_repository.dart';
import '../data/local/cargo_dao.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';

class AdminProvider extends ChangeNotifier {
  AdminProvider(this._repo, this._dao);
  final CargoRepository _repo;
  final CargoDao _dao;
  final _owners = <String, ({String name, String phone})>{};
  StreamSubscription<List<Cargo>>? _subscription;
  List<Cargo> _items = [];
  bool loading = true;
  bool _closed = false;
  String? error;

  String ownerLabel(Cargo c) {
    final user = _owners[c.ownerId]!;
    return '${user.name} • ${user.phone}';
  }

  int count(CargoStatus? status) => status == null
      ? _items.length
      : _items.where((c) => c.status == status).length;

  List<Cargo> search(String input, CargoStatus? filter) {
    final query = input.replaceAll(' ', '').toUpperCase();
    return _items
        .where(
          (c) =>
              (filter == null || c.status == filter) &&
              (c.code.contains(query) ||
                  _owners[c.ownerId]!.phone.contains(query)),
        )
        .toList();
  }

  Cargo? find(String id) => _items.where((c) => c.id == id).firstOrNull;
  Future<void> weigh(Cargo item, double kg) => _repo.weigh(item, kg);
  Future<void> advance(Cargo item) => _repo.advance(item);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    await _subscription?.cancel();
    if (_closed) return;
    _subscription = _repo
        .watchAll()
        .asyncMap(_sync)
        .listen(
          (items) {
            _items = items;
            loading = false;
            error = null;
            notifyListeners();
          },
          onError: (Object e) {
            loading = false;
            error = 'Ачааны мэдээллийг татаж чадсангүй';
            notifyListeners();
          },
        );
  }

  Future<List<Cargo>> _sync(List<Cargo> items) async {
    final groups = <String, List<Cargo>>{};
    for (final item in items) {
      (groups[item.ownerId] ??= []).add(item);
    }
    for (final uid in groups.keys) {
      if (_closed) return [];
      if (!_owners.containsKey(uid)) {
        final owner = await _repo.owner(uid);
        await _dao.saveUser(uid, owner.name, owner.phone);
        _owners[uid] = owner;
      }
    }
    for (final uid in _owners.keys) {
      await _dao.sync(uid, groups[uid] ?? []);
    }
    items.sort(
      (a, b) => b.history[CargoStatus.registered]!.compareTo(
        a.history[CargoStatus.registered]!,
      ),
    );
    return items;
  }

  @override
  void dispose() {
    _closed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
