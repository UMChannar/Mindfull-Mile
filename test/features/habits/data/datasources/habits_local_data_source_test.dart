import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_mile/core/database/app_database.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/features/habits/data/datasources/habits_local_data_source.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late DbChangeNotifier notifier;
  late SqliteHabitsLocalDataSource ds;

  setUp(() async {
    db = await AppDatabase.open(customPath: inMemoryDatabasePath);
    notifier = DbChangeNotifier();
    ds = SqliteHabitsLocalDataSource(db, notifier);
  });

  tearDown(() async {
    await notifier.dispose();
    await db.close();
  });

  test('inserts, reads, logs, and soft-deletes habits in SQLite', () async {
    final nowMs = DateTime.utc(2026, 12, 12).millisecondsSinceEpoch;
    await ds.insertHabit(
      id: 'h1',
      name: 'Morning Walk',
      icon: 'walk',
      type: HabitType.check,
      target: 1,
      unit: '',
      meta: 'Daily',
      nowMs: nowMs,
    );

    final habits = await ds.getHabits();
    expect(habits.length, 1);
    expect(habits.first.name, 'Morning Walk');

    await ds.upsertLog(
      id: 'l1',
      habitId: 'h1',
      dateKey: '2026-12-12',
      value: 1,
      nowMs: nowMs,
    );
    final logs = await ds.getLogsForHabit('h1');
    expect(logs.length, 1);
    expect(logs.first.value, 1);

    await ds.softDeleteHabit('h1', nowMs + 1000);
    expect(await ds.getHabits(), isEmpty);
  });
}
