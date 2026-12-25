import '../../core/pricing.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/cargo.dart';
import '../../models/cargo_status.dart';
import '../../core/validators.dart';

class CargoRepository {
  CargoRepository(this._db);
  final FirebaseFirestore _db;
  CollectionReference<Map<String, dynamic>> get _cargos =>
      _db.collection('cargos');

  Stream<List<Cargo>> watch(String uid) =>
      _watch(_cargos.where('ownerId', isEqualTo: uid));
  Stream<List<Cargo>> watchAll() => _watch(_cargos);

  Stream<List<Cargo>> _watch(Query<Map<String, dynamic>> query) => query
      .snapshots(includeMetadataChanges: true)
      .where((s) => !s.metadata.hasPendingWrites && !s.metadata.isFromCache)
      .map(
        (s) => s.docs.map((doc) {
          final data = doc.data();
          final history = data['history'] as Map;
          return Cargo.fromMap(
            {...data, 'id': doc.id},
            {
              for (final entry in history.entries)
                CargoStatus.values.byName(entry.key): (entry.value as Timestamp)
                    .toDate(),
            },
          );
        }).toList(),
      );

  Future<void> save(String uid, String input, String text, {Cargo? old}) async {
    final error = validateCode(input) ?? validateDescription(text);
    if (error != null) throw FormatException(error);
    final code = input.trim().toUpperCase();
    final ref = _cargos.doc(old?.id);
    final codes = _db.collection('tracking');
    await _db.runTransaction((tx) async {
      if (old != null) await _check(tx, uid, old);
      if (old?.code != code) {
        final key = codes.doc(code);
        if ((await tx.get(key)).exists) {
          throw const FormatException('Трак код бүртгэлтэй байна');
        }
        tx.set(key, {'cargoId': ref.id});
        if (old != null) tx.delete(codes.doc(old.code));
      }
      final fields = {'code': code, 'description': text.trim()};
      if (old == null) {
        tx.set(ref, {
          ...fields,
          'ownerId': uid,
          'status': 'registered',
          'history': {'registered': FieldValue.serverTimestamp()},
        });
      } else {
        tx.update(ref, fields);
      }
    });
  }

  Future<void> _check(Transaction tx, String uid, Cargo item) async {
    final data = (await tx.get(_cargos.doc(item.id))).data();
    if (data == null ||
        data['ownerId'] != uid ||
        data['status'] != 'registered' ||
        data['code'] != item.code ||
        data['description'] != item.description) {
      throw const FormatException(
        'Ачааны мэдээлэл өөрчлөгдсөн байна. Дахин шалгана уу.',
      );
    }
  }

  Future<void> remove(String uid, Cargo item) => _db.runTransaction((tx) async {
    await _check(tx, uid, item);
    tx.delete(_db.collection('tracking').doc(item.code));
    tx.delete(_cargos.doc(item.id));
  });

  Future<({String name, String phone})> owner(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return (name: doc.get('name') as String, phone: doc.get('phone') as String);
  }

  Future<void> weigh(Cargo item, double kg) => _change(item, (tx, ref) {
    if (item.status != CargoStatus.warehouse) {
      throw const FormatException('Зөвхөн агуулахад ирсэн ачааг жинлэнэ');
    }
    tx.update(ref, {'weight': kg, 'price': cargoPrice(kg)});
  });

  Future<void> advance(Cargo item) => _change(item, (tx, ref) {
    final next = item.status.next;
    if (next == null) throw const FormatException('Ачааг аль хэдийн олгосон');
    if (next == CargoStatus.shipping && item.weight == null) {
      throw const FormatException('Эхлээд жин бүртгэнэ үү');
    }
    tx.update(ref, {
      'status': next.name,
      'history.${next.name}': FieldValue.serverTimestamp(),
    });
  });

  // Хоёр админ нэгэн зэрэг дарсан ч нэг алхмаас илүү урагшлахгүй.
  Future<void> _change(
    Cargo item,
    void Function(Transaction, DocumentReference<Map<String, dynamic>>) write,
  ) {
    final ref = _cargos.doc(item.id);
    return _db.runTransaction((tx) async {
      final row = (await tx.get(ref)).data();
      if (row == null ||
          row['status'] != item.status.name ||
          row['weight'] != item.weight ||
          row['code'] != item.code ||
          row['description'] != item.description) {
        throw const FormatException(
          'Ачаа өөрчлөгдсөн байна. Дахин шалгана уу.',
        );
      }
      write(tx, ref);
    });
  }
}
