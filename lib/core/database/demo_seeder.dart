import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:mindful_mile/core/constants/db_tables.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

final class DemoSeeder {
  DemoSeeder(this._db, this._prefs, this._clock, this._notifier);

  final Database _db;
  final PreferencesService _prefs;
  final Clock _clock;
  final DbChangeNotifier _notifier;
  static const Uuid _uuid = Uuid();

  Future<void> seedSessionsFromAssets() async {
    final raw = await rootBundle.loadString('assets/content/sessions.json');
    final list = (jsonDecode(raw) as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final batch = _db.batch();
    for (final item in list) {
      batch.insert(DbTables.sessions, {
        'id': item['id'] as String,
        'title': item['title'] as String,
        'category': item['category'] as String,
        'duration_sec': item['durationSec'] as int,
        'narrator': item['narrator'] as String,
        'audio_asset': item['audioAsset'] as String,
        'rings': item['rings'] as int? ?? 5,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    _notifier.notify(DbTables.sessions);
  }

  Future<void> seedStarterDataIfNeeded() async {
    if (_prefs.demoSeeded) return;

    final now = _clock.now();
    final nowMs = now.toUtc().millisecondsSinceEpoch;

    final starterHabits = [
      (
        id: 'habit-quiet-sitting',
        name: 'Quiet Sitting',
        icon: 'moon',
        type: 'check',
        target: 1,
        unit: '',
        meta: 'Morning · 10 min',
        rate: 0.86,
        doneToday: true,
        todayVal: 1,
      ),
      (
        id: 'habit-water-intake',
        name: 'Water Intake',
        icon: 'drop',
        type: 'count',
        target: 8,
        unit: 'cups',
        meta: 'All day',
        rate: 0.78,
        doneToday: true,
        todayVal: 5,
      ),
      (
        id: 'habit-evening-walk',
        name: 'Evening Walk',
        icon: 'walk',
        type: 'check',
        target: 1,
        unit: '',
        meta: 'Sunset · 20 min',
        rate: 0.68,
        doneToday: false,
        todayVal: 0,
      ),
      (
        id: 'habit-reading',
        name: 'Reading',
        icon: 'book',
        type: 'count',
        target: 10,
        unit: 'pages',
        meta: 'Before sleep',
        rate: 0.74,
        doneToday: true,
        todayVal: 10,
      ),
    ];

    await _db.transaction((txn) async {
      for (var i = 0; i < starterHabits.length; i++) {
        final h = starterHabits[i];
        await txn.insert(DbTables.habits, {
          'id': h.id,
          'name': h.name,
          'icon': h.icon,
          'type': h.type,
          'target': h.target,
          'unit': h.unit,
          'frequency': 'daily',
          'meta': h.meta,
          'sort_order': i,
          'archived': 0,
          'created_at': nowMs,
          'updated_at': nowMs,
          'is_deleted': 0,
          'sync_status': 'pending',
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        // Seed 84 days of history with a natural gap 15 days ago for a 14-day streak
        for (var daysAgo = 83; daysAgo >= 1; daysAgo--) {
          if (daysAgo == 15) continue;
          final day = now.subtract(Duration(days: daysAgo));
          final seed = math.sin(daysAgo * 15.1 + h.rate * 87.3) * 43758.5453;
          final frac = seed - seed.floor();
          final shouldLog =
              (daysAgo <= 14 && h.id == 'habit-quiet-sitting') ||
              (daysAgo <= 6 && h.id != 'habit-reading') ||
              (daysAgo > 15 && frac < h.rate);
          if (!shouldLog) continue;

          final val = h.type == 'count'
              ? (frac < h.rate * 0.65 ? h.target : (h.target * 0.7).round())
              : 1;
          final dayMs = day.toUtc().millisecondsSinceEpoch;
          await txn.insert(DbTables.habitLogs, {
            'id': _uuid.v4(),
            'habit_id': h.id,
            'date': localDateKey(day),
            'value': val,
            'completed_at': dayMs,
            'updated_at': dayMs,
            'is_deleted': 0,
            'sync_status': 'pending',
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }

        if (h.doneToday && h.todayVal > 0) {
          await txn.insert(DbTables.habitLogs, {
            'id': _uuid.v4(),
            'habit_id': h.id,
            'date': localDateKey(now),
            'value': h.todayVal,
            'completed_at': nowMs,
            'updated_at': nowMs,
            'is_deleted': 0,
            'sync_status': 'pending',
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // Seed 12 days of mood entries + session logs for correlation insights
      const moodScores = [4, 5, 3, 4, 2, 4, 4, 5, 4, 3, 5, 4];
      const tagPool = [
        ['Sleep', 'Walk'],
        ['Sleep', 'Reading'],
        ['Work'],
        ['Walk', 'Family'],
        ['Work', 'Solitude'],
        ['Sleep', 'Walk'],
      ];

      for (var i = 0; i < moodScores.length; i++) {
        final daysAgo = moodScores.length - i;
        final day = now.subtract(Duration(days: daysAgo));
        final dayMs = day.toUtc().millisecondsSinceEpoch;
        final score = moodScores[i];
        await txn.insert(DbTables.moodEntries, {
          'id': _uuid.v4(),
          'score': score,
          'tags': jsonEncode(tagPool[i % tagPool.length]),
          'note': '',
          'date': localDateKey(day),
          'created_at': dayMs,
          'updated_at': dayMs,
          'is_deleted': 0,
          'sync_status': 'pending',
        }, conflictAlgorithm: ConflictAlgorithm.ignore);

        if (score >= 4) {
          await txn.insert(DbTables.sessionLogs, {
            'id': _uuid.v4(),
            'session_id': 'session-evening-unwind',
            'date': localDateKey(day),
            'minutes': 5 + (i % 3) * 5,
            'started_at': dayMs,
            'updated_at': dayMs,
            'is_deleted': 0,
            'sync_status': 'pending',
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // Today's mindful minutes
      await txn.insert(DbTables.sessionLogs, {
        'id': _uuid.v4(),
        'session_id': 'session-evening-unwind',
        'date': localDateKey(now),
        'minutes': 10,
        'started_at': nowMs,
        'updated_at': nowMs,
        'is_deleted': 0,
        'sync_status': 'pending',
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    });

    await _prefs.setDemoSeeded(true);
    _notifier.notify(DbTables.habits);
    _notifier.notify(DbTables.habitLogs);
    _notifier.notify(DbTables.moodEntries);
    _notifier.notify(DbTables.sessionLogs);
  }
}
