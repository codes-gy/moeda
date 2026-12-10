import 'dart:io';

import 'package:moeda/core/database/app_database.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// 서비스·마이그레이션 테스트용 실제 SQLite(sqflite_common_ffi) 환경.
/// 테스트마다 새 임시 파일을 만들어 AppDatabase가 그 파일을 쓰게 한다.
class SqliteTestDb {
  SqliteTestDb._(this.dir, this.path);

  final Directory dir;
  final String path;

  static bool _initialized = false;

  static Future<SqliteTestDb> create() async {
    if (!_initialized) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _initialized = true;
    }
    final dir = await Directory.systemTemp.createTemp('moeda_test_');
    final path = join(dir.path, 'moeda.db');
    await AppDatabase.instance.useDatabasePathForTesting(path);
    return SqliteTestDb._(dir, path);
  }

  Future<void> dispose() async {
    await AppDatabase.instance.useDatabasePathForTesting(null);
    await dir.delete(recursive: true);
  }
}
