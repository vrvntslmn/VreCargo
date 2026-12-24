import 'package:sqflite/sqflite.dart';

import '../../models/cargo.dart';
import '../../models/cargo_status.dart';

class CargoDao {
  CargoDao(this._db);
  final Database _db;

  Future<void> saveUser(String uid, String name, String phone) async {
    await _db.rawInsert(
      '''INSERT INTO users(id,name,phone,role) VALUES(?,?,?,'user')
      ON CONFLICT(id) DO UPDATE SET name=excluded.name,phone=excluded.phone''',
      [uid, name, phone],
    );
  }

  // Зөвхөн серверээс ирсэн бүрэн жагсаалтыг нэг гүйлгээгээр хадгална.
  Future<void> sync(String uid, List<Cargo> items) => _db.transaction((
    txn,
  ) async {
    await txn.delete('cargos', where: 'ownerId = ?', whereArgs: [uid]);
    final batch = txn.batch();
    for (final cargo in items) {
      if (cargo.ownerId != uid) throw StateError('Эзэн зөрсөн');
      // Өөр бүртгэл дээр устгаад дахин ашигласан кодын хуучин хуулбарыг солино.
      batch.insert(
        'cargos',
        cargo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final entry in cargo.history.entries) {
        batch.insert('status_history', {
          'cargoId': cargo.id,
          'status': entry.key.name,
          'changedAt': entry.value.millisecondsSinceEpoch,
        });
      }
    }
    await batch.commit(noResult: true);
  });

  Future<List<Cargo>> getAll(String uid) async {
    final rows = await _db.query(
      'cargos',
      where: 'ownerId = ?',
      whereArgs: [uid],
    );
    final result = <Cargo>[];
    for (final row in rows) {
      final events = await _db.query(
        'status_history',
        where: 'cargoId = ?',
        whereArgs: [row['id']],
      );
      result.add(
        Cargo.fromMap(row, {
          for (final event in events)
            CargoStatus.values.byName(event['status'] as String):
                DateTime.fromMillisecondsSinceEpoch(event['changedAt'] as int),
        }),
      );
    }
    return result;
  }
}
