import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:amol_assignment/models/visit.dart';
import 'package:amol_assignment/data/datasources/visit_database.dart';
import 'package:amol_assignment/data/datasources/visit_api.dart';
import 'package:amol_assignment/data/repositories/sql_visit_repository.dart';

class TestDb extends VisitDatabase {
  TestDb() {
    databaseFactory = databaseFactoryFfi;
  }
  final String _path =
      'test_${DateTime.now().microsecondsSinceEpoch}_${_counter++}';
  static int _counter = 0;
  @override
  Future<Database> get db async =>
      _memory ??= await databaseFactory.openDatabase(
        _path,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (d, _) => d.execute(
            'CREATE TABLE visits(id TEXT PRIMARY KEY,shopName TEXT NOT NULL,outcome TEXT NOT NULL,note TEXT,createdAt TEXT NOT NULL,synced INTEGER NOT NULL,attempts INTEGER NOT NULL,lastError TEXT,lastAttemptAt TEXT,photoPath TEXT,syncedAt TEXT)',
          ),
        ),
      );
  Database? _memory;
  @override
  Future<void> close() async {
    await _memory?.close();
    _memory = null;
  }
}

class SequenceApi implements VisitApi {
  SequenceApi(this.failures);
  int failures;
  int calls = 0;
  final Map<String, Visit> server = {};
  bool loseResponse = false;
  @override
  Future<void> upload(Visit v) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw Exception('offline');
    }
    server.putIfAbsent(v.id, () => v);
    if (loseResponse) {
      loseResponse = false;
      throw Exception('response lost');
    }
  }
}

Visit visit(String id) => Visit(
  id: id,
  shopName: id,
  outcome: VisitOutcome.sale,
  createdAt: DateTime.now().toUtc(),
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('success marks visit synced', () async {
    final db = TestDb();
    final api = SequenceApi(0);
    final repo = SqlVisitRepository(db, api, random: Random(1));
    await repo.add(visit('a'));
    await repo.sync();
    expect((await db.all()).single.synced, isTrue);
    expect((await db.all()).single.syncedAt, isNotNull);
    await repo.close();
  });
  test('failure keeps data and increments attempts', () async {
    final db = TestDb();
    final repo = SqlVisitRepository(db, SequenceApi(1), random: Random(1));
    await repo.add(visit('a'));
    await repo.sync();
    final saved = (await db.all()).single;
    expect(saved.synced, isFalse);
    expect(saved.attempts, 1);
    expect(saved.lastError, isNotNull);
    await repo.close();
  });
  test(
    'retry after failures eventually syncs and duplicate is ignored',
    () async {
      final db = TestDb();
      final api = SequenceApi(2);
      final repo = SqlVisitRepository(db, api, random: Random(1));
      await repo.add(visit('a'));
      await repo.sync();
      await db.update(
        (await db.all()).single.copyWith(lastAttemptAt: DateTime.utc(2000)),
      );
      await repo.sync();
      await db.update(
        (await db.all()).single.copyWith(lastAttemptAt: DateTime.utc(2000)),
      );
      api.loseResponse = true;
      await repo.sync();
      await db.update(
        (await db.all()).single.copyWith(lastAttemptAt: DateTime.utc(2000)),
      );
      await repo.sync();
      expect(api.server.length, 1);
      expect((await db.all()).single.synced, true);
      await repo.close();
    },
  );
  test('partial failure does not block other visits', () async {
    final db = TestDb();
    final api = SequenceApi(1);
    final repo = SqlVisitRepository(db, api, random: Random(1));
    await repo.add(visit('a'));
    await repo.add(visit('b'));
    await repo.sync();
    expect(api.calls, 2);
    expect((await db.all()).where((v) => v.synced).length, 1);
    await repo.close();
  });
  test('simultaneous sync shares a single run', () async {
    final db = TestDb();
    final api = SequenceApi(0);
    final repo = SqlVisitRepository(db, api, random: Random(1));
    await repo.add(visit('a'));
    await Future.wait([repo.sync(), repo.sync()]);
    expect(api.calls, 1);
    await repo.close();
  });
}
