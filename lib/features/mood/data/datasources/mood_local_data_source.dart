import 'dart:convert';

import 'package:mindful_mile/core/constants/db_tables.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/features/mood/data/models/mood_entry_model.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class MoodLocalDataSource {
  Stream<void> watchChanges();
  Future<List<MoodEntryModel>> getEntries();
  Future<Set<String>> getMeditationDateKeys();
  Future<void> insertEntry({
    required String id,
    required int score,
    required List<String> tags,
    required String note,
    required String dateKey,
    required int nowMs,
  });
}

final class SqliteMoodLocalDataSource implements MoodLocalDataSource {
  const SqliteMoodLocalDataSource(this._db, this._notifier);

  final Database _db;
  final DbChangeNotifier _notifier;

  @override
  Stream<void> watchChanges() =>
      _notifier.watchTables({DbTables.moodEntries, DbTables.sessionLogs});

  @override
  Future<List<MoodEntryModel>> getEntries() async {
    try {
      final rows = await _db.query(
        DbTables.moodEntries,
        where: 'is_deleted = 0',
        orderBy: 'created_at DESC',
      );
      return rows.map(MoodEntryModel.fromMap).toList();
    } catch (e) {
      throw CacheException('Failed to load mood entries: $e');
    }
  }

  @override
  Future<Set<String>> getMeditationDateKeys() async {
    try {
      final rows = await _db.query(
        DbTables.sessionLogs,
        columns: ['date'],
        distinct: true,
        where: 'is_deleted = 0',
      );
      return rows.map((r) => r['date']! as String).toSet();
    } catch (e) {
      throw CacheException('Failed to load session dates: $e');
    }
  }

  @override
  Future<void> insertEntry({
    required String id,
    required int score,
    required List<String> tags,
    required String note,
    required String dateKey,
    required int nowMs,
  }) async {
    try {
      await _db.insert(DbTables.moodEntries, {
        'id': id,
        'score': score,
        'tags': jsonEncode(tags),
        'note': note,
        'date': dateKey,
        'created_at': nowMs,
        'updated_at': nowMs,
        'is_deleted': 0,
        'sync_status': 'pending',
      });
      _notifier.notify(DbTables.moodEntries);
    } catch (e) {
      throw CacheException('Failed to save mood entry: $e');
    }
  }
}
