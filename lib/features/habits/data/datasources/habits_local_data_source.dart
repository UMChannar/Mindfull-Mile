import 'package:mindful_mile/core/constants/db_tables.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/features/habits/data/models/habit_model.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class HabitsLocalDataSource {
  Stream<void> watchChanges();
  Future<List<HabitModel>> getHabits();
  Future<HabitModel?> getHabitById(String habitId);
  Future<List<HabitLogModel>> getLogsForHabit(String habitId);
  Future<List<HabitLogModel>> getAllLogs();
  Future<void> upsertLog({
    required String id,
    required String habitId,
    required String dateKey,
    required int value,
    required int nowMs,
  });
  Future<void> deleteLog(String habitId, String dateKey);
  Future<void> insertHabit({
    required String id,
    required String name,
    required String icon,
    required HabitType type,
    required int target,
    required String unit,
    required String meta,
    required int nowMs,
  });
  Future<void> softDeleteHabit(String habitId, int nowMs);
}

final class SqliteHabitsLocalDataSource implements HabitsLocalDataSource {
  const SqliteHabitsLocalDataSource(this._db, this._notifier);

  final Database _db;
  final DbChangeNotifier _notifier;

  @override
  Stream<void> watchChanges() =>
      _notifier.watchTables({DbTables.habits, DbTables.habitLogs});

  @override
  Future<List<HabitModel>> getHabits() async {
    try {
      final rows = await _db.query(
        DbTables.habits,
        where: 'is_deleted = 0 AND archived = 0',
        orderBy: 'sort_order ASC, created_at DESC',
      );
      return rows.map(HabitModel.fromMap).toList();
    } catch (e) {
      throw CacheException('Failed to load habits: $e');
    }
  }

  @override
  Future<HabitModel?> getHabitById(String habitId) async {
    try {
      final rows = await _db.query(
        DbTables.habits,
        where: 'id = ? AND is_deleted = 0',
        whereArgs: [habitId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return HabitModel.fromMap(rows.first);
    } catch (e) {
      throw CacheException('Failed to load habit: $e');
    }
  }

  @override
  Future<List<HabitLogModel>> getLogsForHabit(String habitId) async {
    try {
      final rows = await _db.query(
        DbTables.habitLogs,
        where: 'habit_id = ? AND is_deleted = 0',
        whereArgs: [habitId],
      );
      return rows.map(HabitLogModel.fromMap).toList();
    } catch (e) {
      throw CacheException('Failed to load habit logs: $e');
    }
  }

  @override
  Future<List<HabitLogModel>> getAllLogs() async {
    try {
      final rows = await _db.query(DbTables.habitLogs, where: 'is_deleted = 0');
      return rows.map(HabitLogModel.fromMap).toList();
    } catch (e) {
      throw CacheException('Failed to load all habit logs: $e');
    }
  }

  @override
  Future<void> upsertLog({
    required String id,
    required String habitId,
    required String dateKey,
    required int value,
    required int nowMs,
  }) async {
    try {
      await _db.insert(DbTables.habitLogs, {
        'id': id,
        'habit_id': habitId,
        'date': dateKey,
        'value': value,
        'completed_at': nowMs,
        'updated_at': nowMs,
        'is_deleted': 0,
        'sync_status': 'pending',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      _notifier.notify(DbTables.habitLogs);
    } catch (e) {
      throw CacheException('Failed to save habit log: $e');
    }
  }

  @override
  Future<void> deleteLog(String habitId, String dateKey) async {
    try {
      await _db.delete(
        DbTables.habitLogs,
        where: 'habit_id = ? AND date = ?',
        whereArgs: [habitId, dateKey],
      );
      _notifier.notify(DbTables.habitLogs);
    } catch (e) {
      throw CacheException('Failed to delete habit log: $e');
    }
  }

  @override
  Future<void> insertHabit({
    required String id,
    required String name,
    required String icon,
    required HabitType type,
    required int target,
    required String unit,
    required String meta,
    required int nowMs,
  }) async {
    try {
      await _db.insert(DbTables.habits, {
        'id': id,
        'name': name,
        'icon': icon,
        'type': type.name,
        'target': target,
        'unit': unit,
        'frequency': 'daily',
        'meta': meta,
        'sort_order': 0,
        'archived': 0,
        'created_at': nowMs,
        'updated_at': nowMs,
        'is_deleted': 0,
        'sync_status': 'pending',
      });
      _notifier.notify(DbTables.habits);
    } catch (e) {
      throw CacheException('Failed to create habit: $e');
    }
  }

  @override
  Future<void> softDeleteHabit(String habitId, int nowMs) async {
    try {
      await _db.update(
        DbTables.habits,
        {'is_deleted': 1, 'updated_at': nowMs, 'sync_status': 'pending'},
        where: 'id = ?',
        whereArgs: [habitId],
      );
      _notifier.notify(DbTables.habits);
    } catch (e) {
      throw CacheException('Failed to delete habit: $e');
    }
  }
}
