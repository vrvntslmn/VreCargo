import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vre_cargo/data/firebase/cargo_repository.dart';
import 'package:vre_cargo/models/cargo.dart';
import 'package:vre_cargo/models/cargo_status.dart';

void main() {
  late CargoRepository repo;
  late DocumentReference<Map<String, dynamic>> ref;
  Future<Cargo> read() async {
    final row = (await ref.get()).data()!;
    return Cargo.fromMap(
      {...row, 'id': ref.id},
      {
        for (final e in (row['history'] as Map).entries)
          CargoStatus.values.byName(e.key): (e.value as Timestamp).toDate(),
      },
    );
  }

  setUp(() async {
    final db = FakeFirebaseFirestore();
    repo = CargoRepository(db);
    await repo.save('demo', 'TEST251351', 'Ном');
    ref = (await db.collection('cargos').get()).docs.single.reference;
  });
  test('Зөвхөн агуулахад жинлэж, жингүй үед тээвэрлэхгүй', () async {
    final first = await read();
    await expectLater(repo.weigh(first, 2), throwsFormatException);
    await repo.advance(first);
    final warehouse = await read();
    await expectLater(repo.advance(warehouse), throwsFormatException);
    await expectLater(repo.weigh(warehouse, 1001), throwsArgumentError);
    await repo.weigh(warehouse, 0.5);
    expect((await read()).price, 3000);
  });
  test('Давхар дарахад хоёр шат ахихгүй', () async {
    final item = await read();
    await repo.advance(item);
    await expectLater(repo.advance(item), throwsFormatException);
    expect((await read()).status, CargoStatus.warehouse);
  });
  test('Жин, үнэ, таван огноо хадгалагдаж, олгоход төлбөр хасагдана', () async {
    await repo.advance(await read());
    await repo.weigh(await read(), 2.5);
    expect((await read()).payable, 6500);
    for (final status in [
      CargoStatus.shipping,
      CargoStatus.arrived,
      CargoStatus.delivered,
    ]) {
      await repo.advance(await read());
      final item = await read();
      expect(item.status, status);
      expect(item.history.length, status.index + 1);
      await expectLater(repo.weigh(item, 1), throwsFormatException);
    }
    final last = await read();
    expect(last.payable, 0);
    expect(last.price, 6500);
    await expectLater(repo.advance(last), throwsFormatException);
  });
}
