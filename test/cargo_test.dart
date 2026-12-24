import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vre_cargo/core/validators.dart';
import 'package:vre_cargo/data/firebase/cargo_repository.dart';
import 'package:vre_cargo/data/local/cargo_dao.dart';
import 'package:vre_cargo/data/local/app_database.dart';
import 'package:vre_cargo/models/cargo.dart';
import 'package:vre_cargo/models/cargo_status.dart';

void main() {
  final time = DateTime(2026, 12, 24, 10);
  Cargo item({CargoStatus status = CargoStatus.registered}) => Cargo(
    id: 'item',
    ownerId: 'a',
    code: 'SF123456',
    description: 'Ном',
    history: {CargoStatus.registered: time},
    status: status,
    price: 5200,
  );
  test('Трак кодын урт ба тэмдэгтүүд', () {
    for (final code in ['abc12345', '12345678901234567890']) {
      expect(validateCode(code), isNull);
    }
    for (final code in [
      '1234567',
      '123456789012345678901',
      'АБ123456',
      'ABC-1234',
      'ß1234567',
    ]) {
      expect(validateCode(code), isNotNull);
    }
    expect(validateDescription('  '), isNotNull);
  });
  test('Олгосон ачааны үнийг нэмэхгүй', () {
    expect(item().payable, 5200);
    expect(item(status: CargoStatus.delivered).payable, 0);
    expect(item(status: CargoStatus.warehouse).canEdit, isFalse);
  });
  test('SQLite түүх болон ачааг хамтад нь хадгалж устгана', () async {
    sqfliteFfiInit();
    final db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final dao = CargoDao(db);
    await dao.saveUser('a', 'Сараа', '81111111');
    await dao.sync('a', [item()]);
    expect(
      (await dao.getAll('a')).single.history[CargoStatus.registered],
      time,
    );
    expect(await dao.getAll('b'), isEmpty);
    await dao.sync('a', []);
    expect(await db.query('status_history'), isEmpty);
  });
  test('Код том үсгээр хадгалагдаж, бусад хэрэглэгчид давхардахгүй', () async {
    final db = FakeFirebaseFirestore();
    final repo = CargoRepository(db);
    await repo.save('a', 'sf123456', 'Ном');
    expect(
      (await db.collection('cargos').get()).docs.single.get('code'),
      'SF123456',
    );
    await expectLater(
      repo.save('b', 'SF123456', 'Бараа'),
      throwsFormatException,
    );
  });
  test('Эзэн, төлөв шалгах, код солих, устгах', () async {
    final db = FakeFirebaseFirestore();
    final repo = CargoRepository(db);
    final ref = db.collection('cargos').doc('item');
    await ref.set(item().toMap());
    await db.collection('tracking').doc('SF123456').set({'cargoId': 'item'});
    await expectLater(repo.remove('b', item()), throwsFormatException);
    await ref.update({'status': 'warehouse'});
    await expectLater(
      repo.save('a', 'SF123457', 'Test', old: item()),
      throwsFormatException,
    );
    await ref.update({'status': 'registered'});
    await repo.save('a', 'SF123457', 'Test', old: item());
    expect(
      (await db.collection('tracking').doc('SF123456').get()).exists,
      isFalse,
    );
    await repo.remove(
      'a',
      Cargo.fromMap((await ref.get()).data()!, item().history),
    );
    expect((await ref.get()).exists, isFalse);
    expect((await db.collection('tracking').get()).docs, isEmpty);
  });
}
