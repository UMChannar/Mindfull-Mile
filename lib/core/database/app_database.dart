import 'package:mindful_mile/core/database/migrations.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static Future<Database> open({String? customPath}) async {
    final dbPath =
        customPath ?? p.join(await getDatabasesPath(), 'mindful_mile.db');

    return openDatabase(
      dbPath,
      version: kDatabaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _runMigrations(db, 0, version);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _runMigrations(db, oldVersion, newVersion);
      },
    );
  }

  static Future<void> _runMigrations(
    Database db,
    int fromVersion,
    int toVersion,
  ) async {
    for (var v = fromVersion + 1; v <= toVersion; v++) {
      final statements = kDatabaseMigrations[v];
      if (statements == null) continue;
      for (final sql in statements) {
        await db.execute(sql);
      }
    }
  }
}
