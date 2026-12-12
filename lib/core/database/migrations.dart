import 'package:mindful_mile/core/constants/db_tables.dart';

const int kDatabaseVersion = 1;

final Map<int, List<String>> kDatabaseMigrations = {
  1: [
    '''
    CREATE TABLE ${DbTables.habits} (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      icon TEXT NOT NULL,
      type TEXT NOT NULL,
      target INTEGER NOT NULL DEFAULT 1,
      unit TEXT NOT NULL DEFAULT '',
      frequency TEXT NOT NULL DEFAULT 'daily',
      meta TEXT NOT NULL DEFAULT '',
      sort_order INTEGER NOT NULL DEFAULT 0,
      archived INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      sync_status TEXT NOT NULL DEFAULT 'pending'
    )
    ''',
    '''
    CREATE TABLE ${DbTables.habitLogs} (
      id TEXT PRIMARY KEY,
      habit_id TEXT NOT NULL,
      date TEXT NOT NULL,
      value INTEGER NOT NULL DEFAULT 1,
      completed_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      sync_status TEXT NOT NULL DEFAULT 'pending',
      FOREIGN KEY (habit_id) REFERENCES ${DbTables.habits}(id) ON DELETE CASCADE
    )
    ''',
    'CREATE UNIQUE INDEX idx_habit_logs_habit_date ON ${DbTables.habitLogs}(habit_id, date)',
    'CREATE INDEX idx_habit_logs_date ON ${DbTables.habitLogs}(date)',
    '''
    CREATE TABLE ${DbTables.moodEntries} (
      id TEXT PRIMARY KEY,
      score INTEGER NOT NULL,
      tags TEXT NOT NULL DEFAULT '[]',
      note TEXT NOT NULL DEFAULT '',
      date TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      sync_status TEXT NOT NULL DEFAULT 'pending'
    )
    ''',
    'CREATE INDEX idx_mood_entries_date ON ${DbTables.moodEntries}(date)',
    '''
    CREATE TABLE ${DbTables.sessions} (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      duration_sec INTEGER NOT NULL,
      narrator TEXT NOT NULL,
      audio_asset TEXT NOT NULL,
      rings INTEGER NOT NULL DEFAULT 5
    )
    ''',
    '''
    CREATE TABLE ${DbTables.sessionLogs} (
      id TEXT PRIMARY KEY,
      session_id TEXT NOT NULL,
      date TEXT NOT NULL,
      minutes INTEGER NOT NULL,
      started_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      sync_status TEXT NOT NULL DEFAULT 'pending'
    )
    ''',
    'CREATE INDEX idx_session_logs_date ON ${DbTables.sessionLogs}(date)',
  ],
};
