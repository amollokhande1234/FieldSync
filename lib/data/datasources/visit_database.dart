import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../models/visit.dart';

class VisitDatabase {
  Database? _db;
  Future<Database> get db async => _db ??= await openDatabase(
    p.join(await getDatabasesPath(), 'field_visits.db'),
    version: 3,
    onCreate: (d, _) => d.execute(
      'CREATE TABLE visits(id TEXT PRIMARY KEY,shopName TEXT NOT NULL,outcome TEXT NOT NULL,note TEXT,createdAt TEXT NOT NULL,synced INTEGER NOT NULL,attempts INTEGER NOT NULL,lastError TEXT,lastAttemptAt TEXT,photoPath TEXT,syncedAt TEXT)',
    ),
    onUpgrade: (d, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await d.execute('ALTER TABLE visits ADD COLUMN photoPath TEXT');
      }
      if (oldVersion < 3) {
        await d.execute('ALTER TABLE visits ADD COLUMN syncedAt TEXT');
      }
    },
  );
  Future<void> insert(Visit v) async => (await db).insert('visits', v.toMap());
  Future<List<Visit>> all() async => (await (await db).query(
    'visits',
    orderBy: 'createdAt DESC',
  )).map(Visit.fromMap).toList();
  Future<List<Visit>> pending() async => (await (await db).query(
    'visits',
    where: 'synced=0',
  )).map(Visit.fromMap).toList();
  Future<void> update(Visit v) async =>
      (await db).update('visits', v.toMap(), where: 'id=?', whereArgs: [v.id]);
  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
