import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/habits/data/datasources/habits_local_data_source.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/repositories/habits_repository.dart';
import 'package:mindful_mile/features/habits/domain/services/streak_calculator.dart';
import 'package:uuid/uuid.dart';

final class HabitsRepositoryImpl implements HabitsRepository {
  HabitsRepositoryImpl(this._local, this._streakCalculator, this._clock);

  final HabitsLocalDataSource _local;
  final StreakCalculator _streakCalculator;
  final Clock _clock;
  static const Uuid _uuid = Uuid();

  @override
  Stream<Result<List<HabitWithProgress>>> watchHabitsWithProgress() {
    return _local.watchChanges().asyncMap((_) => guard(_loadHabitsProgress));
  }

  Future<List<HabitWithProgress>> _loadHabitsProgress() async {
    final now = _clock.now();
    final todayKey = localDateKey(now);
    final habits = (await _local.getHabits()).map((m) => m.toEntity()).toList();
    final allLogs = (await _local.getAllLogs())
        .map((m) => m.toEntity())
        .toList();

    final logsByHabit = <String, List<HabitLog>>{};
    for (final log in allLogs) {
      (logsByHabit[log.habitId] ??= []).add(log);
    }

    return habits.map((habit) {
      final habitLogs = logsByHabit[habit.id] ?? const [];
      var todayVal = 0;
      for (final log in habitLogs) {
        if (log.dateKey == todayKey) {
          todayVal = log.value;
          break;
        }
      }
      final summary = _streakCalculator.calculate(
        habit: habit,
        logs: habitLogs,
        today: now,
      );
      return HabitWithProgress(
        habit: habit,
        todayValue: todayVal,
        currentStreak: summary.current,
        bestStreak: summary.best,
      );
    }).toList();
  }

  @override
  Future<Result<HabitDetailData>> getHabitDetail(String habitId) {
    return guard(() async {
      final model = await _local.getHabitById(habitId);
      if (model == null) {
        throw const CacheException('Ritual not found');
      }
      final habit = model.toEntity();
      final logs = (await _local.getLogsForHabit(habitId))
          .map((m) => m.toEntity())
          .toList();
      final now = _clock.now();
      final summary = _streakCalculator.calculate(
        habit: habit,
        logs: logs,
        today: now,
      );
      final heatmap = _streakCalculator.buildHeatmap(
        habit: habit,
        logs: logs,
        today: now,
      );
      return HabitDetailData(
        habit: habit,
        currentStreak: summary.current,
        bestStreak: summary.best,
        thirtyDayPercent: summary.thirtyDayPercent,
        heatmapLevels: heatmap,
      );
    });
  }

  @override
  Future<Result<void>> toggleCheckHabit(String habitId) {
    return guard(() async {
      final now = _clock.now();
      final todayKey = localDateKey(now);
      final logs = await _local.getLogsForHabit(habitId);
      final existing = logs.where((l) => l.dateKey == todayKey).firstOrNull;
      if (existing != null && existing.value >= 1) {
        await _local.deleteLog(habitId, todayKey);
      } else {
        await _local.upsertLog(
          id: existing?.id ?? _uuid.v4(),
          habitId: habitId,
          dateKey: todayKey,
          value: 1,
          nowMs: now.toUtc().millisecondsSinceEpoch,
        );
      }
    });
  }

  @override
  Future<Result<void>> updateCountHabit(String habitId, int delta) {
    return guard(() async {
      final now = _clock.now();
      final todayKey = localDateKey(now);
      final logs = await _local.getLogsForHabit(habitId);
      final existing = logs.where((l) => l.dateKey == todayKey).firstOrNull;
      final nextVal = (existing?.value ?? 0) + delta;
      if (nextVal <= 0) {
        await _local.deleteLog(habitId, todayKey);
      } else {
        await _local.upsertLog(
          id: existing?.id ?? _uuid.v4(),
          habitId: habitId,
          dateKey: todayKey,
          value: nextVal,
          nowMs: now.toUtc().millisecondsSinceEpoch,
        );
      }
    });
  }

  @override
  Future<Result<Habit>> createHabit({
    required String name,
    required String icon,
    required HabitType type,
    required int target,
    required String unit,
    required String meta,
  }) {
    return guard(() async {
      final trimmed = name.trim();
      if (trimmed.isEmpty) {
        throw const ValidationException('Please enter a ritual name.');
      }
      final now = _clock.now();
      final nowMs = now.toUtc().millisecondsSinceEpoch;
      final id = _uuid.v4();
      final safeTarget = type == HabitType.check ? 1 : target.clamp(1, 99);
      await _local.insertHabit(
        id: id,
        name: trimmed,
        icon: icon,
        type: type,
        target: safeTarget,
        unit: unit.trim(),
        meta: meta.trim().isEmpty ? 'Daily' : meta.trim(),
        nowMs: nowMs,
      );
      return Habit(
        id: id,
        name: trimmed,
        icon: icon,
        type: type,
        target: safeTarget,
        unit: unit.trim(),
        frequency: 'daily',
        meta: meta.trim().isEmpty ? 'Daily' : meta.trim(),
        sortOrder: 0,
        archived: false,
        createdAt: now.toUtc(),
      );
    });
  }

  @override
  Future<Result<void>> deleteHabit(String habitId) {
    return guard(() async {
      await _local.softDeleteHabit(
        habitId,
        _clock.now().toUtc().millisecondsSinceEpoch,
      );
    });
  }

  @override
  Future<Result<int>> getOverallStreak() {
    return guard(() async {
      final logs = await _local.getAllLogs();
      final activeKeys = logs
          .where((l) => l.value > 0)
          .map((l) => l.dateKey)
          .toSet();
      return _streakCalculator.calculateOverallStreak(
        activeDateKeys: activeKeys,
        today: _clock.now(),
      );
    });
  }
}
