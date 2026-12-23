import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vre_cargo/data/firebase/auth_repository.dart';
import 'package:vre_cargo/data/local/app_database.dart';
import 'package:vre_cargo/providers/auth_provider.dart';
import 'package:vre_cargo/providers/settings_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Хуучин горим сэргэж, шинэ сонголт хадгалагдана', () async {
    SharedPreferences.setMockInitialValues({'dark': true});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsProvider(prefs);
    expect(settings.isDark, isTrue);
    settings.setDarkMode(false);
    expect(SettingsProvider(prefs).isDark, isFalse);
  });

  test('SQLite эзэнгүй ачаа хадгалахгүй', () async {
    sqfliteFfiInit();
    final db = await openAppDatabase(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    addTearDown(db.close);
    final cargo = {
      'id': '1',
      'ownerId': 'u',
      'code': 'AB123456',
      'description': 'Ном',
      'status': 'registered',
    };
    await expectLater(
      db.insert('cargos', cargo),
      throwsA(isA<DatabaseException>()),
    );
    await db.insert('users', {
      'id': 'u',
      'name': 'Бат',
      'phone': '99112233',
      'role': 'user',
    });
    await db.insert('cargos', cargo);
    expect(await db.query('cargos'), hasLength(1));
  });

  test('Шинэ хэрэглэгчийн эрх сэргэж, гарахад арилна', () async {
    final repo = AuthRepository(MockFirebaseAuth(), FakeFirebaseFirestore());
    final auth = AuthProvider(repo);
    await auth.register('Бат', '99112233', 'test123');
    expect(auth.error, isNull);
    expect(auth.role, 'user');
    final restored = AuthProvider(repo);
    await restored.restore();
    expect(restored.role, 'user');
    await restored.logout();
    expect(restored.role, isNull);
    expect(repo.isSignedIn, isFalse);
  });
}
