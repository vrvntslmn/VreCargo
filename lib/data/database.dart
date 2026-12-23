import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> openCargoDatabase() async {
  final folder = await getDatabasesPath();
  return openDatabase(
    join(folder, 'vrecargo.db'),
    version: 1,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: (db, version) async {
      await db.execute('''CREATE TABLE users(
        id TEXT PRIMARY KEY, name TEXT NOT NULL, phone TEXT UNIQUE NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('user','admin')))''');
      await db.execute('''CREATE TABLE cargos(
        id TEXT PRIMARY KEY, ownerId TEXT NOT NULL REFERENCES users(id),
        code TEXT UNIQUE NOT NULL, description TEXT NOT NULL, status TEXT NOT NULL,
        weight REAL CHECK(weight > 0 AND weight <= 1000), price INTEGER)''');
      await db.execute('''CREATE TABLE status_history(
        cargoId TEXT NOT NULL REFERENCES cargos(id) ON DELETE CASCADE,
        status TEXT NOT NULL, changedAt INTEGER NOT NULL,
        PRIMARY KEY(cargoId,status))''');
    },
  );
}
