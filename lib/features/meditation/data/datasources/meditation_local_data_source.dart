import 'package:mindful_mile/core/constants/db_tables.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class MeditationLocalDataSource {
  Future<List<MeditationSession>> getSessions();
  Future<MeditationSession?> getSessionById(String sessionId);
  Future<void> insertSessionLog({
    required String id,
    required String sessionId,
    required String dateKey,
    required int minutes,
    required int nowMs,
  });
  Future<int> getMinutesForDate(String dateKey);
}

final class SqliteMeditationLocalDataSource
    implements MeditationLocalDataSource {
  const SqliteMeditationLocalDataSource(this._db, this._notifier);

  final Database _db;
  final DbChangeNotifier _notifier;

  @override
  Future<List<MeditationSession>> getSessions() async {
    try {
      final rows = await _db.query(DbTables.sessions);
      return rows.map(_mapSession).toList();
    } catch (e) {
      throw CacheException('Failed to load sessions: $e');
    }
  }

  @override
  Future<MeditationSession?> getSessionById(String sessionId) async {
    try {
      final rows = await _db.query(
        DbTables.sessions,
        where: 'id = ?',
        whereArgs: [sessionId],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return _mapSession(rows.first);
    } catch (e) {
      throw CacheException('Failed to load session: $e');
    }
  }

  @override
  Future<void> insertSessionLog({
    required String id,
    required String sessionId,
    required String dateKey,
    required int minutes,
    required int nowMs,
  }) async {
    try {
      await _db.insert(DbTables.sessionLogs, {
        'id': id,
        'session_id': sessionId,
        'date': dateKey,
        'minutes': minutes,
        'started_at': nowMs,
        'updated_at': nowMs,
        'is_deleted': 0,
        'sync_status': 'pending',
      });
      _notifier.notify(DbTables.sessionLogs);
    } catch (e) {
      throw CacheException('Failed to log session: $e');
    }
  }

  @override
  Future<int> getMinutesForDate(String dateKey) async {
    try {
      final rows = await _db.rawQuery(
        'SELECT COALESCE(SUM(minutes), 0) AS total '
        'FROM ${DbTables.sessionLogs} '
        'WHERE date = ? AND is_deleted = 0',
        [dateKey],
      );
      return (rows.first['total'] as int?) ?? 0;
    } catch (e) {
      throw CacheException('Failed to read mindful minutes: $e');
    }
  }

  MeditationSession _mapSession(Map<String, Object?> map) {
    return MeditationSession(
      id: map['id']! as String,
      title: map['title']! as String,
      category: map['category']! as String,
      durationSec: map['duration_sec']! as int,
      narrator: map['narrator']! as String,
      audioAsset: map['audio_asset']! as String,
      rings: (map['rings'] as int?) ?? 5,
    );
  }
}
