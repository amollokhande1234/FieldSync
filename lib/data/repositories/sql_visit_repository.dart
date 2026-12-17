import 'dart:async';
import 'dart:math';

import '../../models/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/visit_database.dart';
import '../datasources/visit_api.dart';
import '../datasources/visit_photo_storage.dart';

class SqlVisitRepository implements VisitRepository {
  SqlVisitRepository(this.database, this.api, {Random? random, this._photos})
    : _random = random ?? Random();
  final VisitDatabase database;
  final VisitApi api;
  final Random _random;
  final VisitPhotoStorage? _photos;
  Future<void>? _running;
  @override
  Future<List<Visit>> today() async {
    final now = DateTime.now();
    return (await database.all()).where((v) {
      final d = v.createdAt.toLocal();
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();
  }

  @override
  Future<void> add(Visit v) async {
    Visit stored = v;
    final sourcePhotoPath = v.photoPath;
    final photoStorage = _photos;
    if (sourcePhotoPath != null && photoStorage != null) {
      final durablePath = await photoStorage.persist(v.id, sourcePhotoPath);
      stored = v.copyWith(photoPath: durablePath);
    }
    try {
      await database.insert(stored);
    } catch (_) {
      if (stored.photoPath != null && stored.photoPath != v.photoPath) {
        await _photos?.delete(stored.photoPath!);
      }
      rethrow;
    }
  }

  @override
  Future<void> sync() {
    if (_running != null) return _running!;
    final run = _sync();
    _running = run;
    return run.whenComplete(() => _running = null);
  }

  Future<void> _sync() async {
    for (final v in await database.pending()) {
      final due =
          v.lastAttemptAt == null ||
          DateTime.now()
                  .toUtc()
                  .difference(v.lastAttemptAt!)
                  .compareTo(_delay(v.attempts - 1)) >=
              0;
      if (!due) continue;
      final attempt = v.copyWith(
        attempts: v.attempts + 1,
        lastAttemptAt: DateTime.now().toUtc(),
      );
      await database.update(attempt);
      try {
        await api.upload(v).timeout(const Duration(seconds: 5));
        await database.update(
          attempt.copyWith(
            synced: true,
            clearError: true,
            syncedAt: DateTime.now().toUtc(),
          ),
        );
      } catch (e) {
        await database.update(attempt.copyWith(lastError: e.toString()));
      }
    }
  }

  Duration _delay(int n) => Duration(
    milliseconds: min(
      60000,
      min(60000, 2000 * (1 << min(n, 5))) + _random.nextInt(1000),
    ),
  );
  @override
  Future<void> close() => database.close();
}
