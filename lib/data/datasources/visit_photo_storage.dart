import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Copies picker cache files into an app-owned directory before persisting them.
class VisitPhotoStorage {
  Future<String> persist(String visitId, String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException('Selected photo is missing', sourcePath);
    }
    final root = Directory(p.join(await getDatabasesPath(), 'visit_photos'));
    await root.create(recursive: true);
    final extension = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath);
    final destination = p.join(root.path, '$visitId$extension');
    return (await source.copy(destination)).path;
  }

  Future<void> delete(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
