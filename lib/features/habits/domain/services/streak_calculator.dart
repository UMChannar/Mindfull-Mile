import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/services/habit_scheduler.dart';

final class StreakSummary {
  const StreakSummary({
    required this.current,
    required this.best,
    required this.thirtyDayPercent,
  });

  final int current;
  final int best;
  final int thirtyDayPercent;
}

/// Pure Dart calculator for per-habit and overall streaks.
final class StreakCalculator {
  const StreakCalculator(this._scheduler);

  final HabitScheduler _scheduler;

  StreakSummary calculate({
    required Habit habit,
    required List<HabitLog> logs,
    required DateTime today,
  }) {
    final completedDates = <String>{};
    for (final log in logs) {
      final met = habit.type == HabitType.check
          ? log.value >= 1
          : log.value >= habit.target;
      if (met) {
        completedDates.add(log.dateKey);
      }
    }

    final normalizedToday = DateTime(today.year, today.month, today.day);

    // Current streak: start from today if completed, otherwise yesterday
    var current = 0;
    var cursor = completedDates.contains(localDateKey(normalizedToday))
        ? normalizedToday
        : normalizedToday.subtract(const Duration(days: 1));

    for (var i = 0; i < 365; i++) {
      final due = _scheduler.isDueOn(habit, cursor);
      if (!due) {
        cursor = cursor.subtract(const Duration(days: 1));
        continue;
      }
      if (completedDates.contains(localDateKey(cursor))) {
        current++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // Best streak across last 180 days
    var best = 0;
    var running = 0;
    for (var i = 179; i >= 0; i--) {
      final day = normalizedToday.subtract(Duration(days: i));
      if (!_scheduler.isDueOn(habit, day)) continue;
      if (completedDates.contains(localDateKey(day))) {
        running++;
        if (running > best) best = running;
      } else {
        running = 0;
      }
    }
    if (current > best) best = current;

    // 30-day completion %
    var dueCount = 0;
    var doneCount = 0;
    for (var i = 0; i < 30; i++) {
      final day = normalizedToday.subtract(Duration(days: i));
      if (!_scheduler.isDueOn(habit, day)) continue;
      dueCount++;
      if (completedDates.contains(localDateKey(day))) doneCount++;
    }
    final pct = dueCount == 0 ? 0 : ((doneCount / dueCount) * 100).round();

    return StreakSummary(current: current, best: best, thirtyDayPercent: pct);
  }

  /// Generates 84 intensity levels (0..3) covering the last 12 weeks up to today.
  List<int> buildHeatmap({
    required Habit habit,
    required List<HabitLog> logs,
    required DateTime today,
  }) {
    final valueByDate = <String, int>{
      for (final log in logs) log.dateKey: log.value,
    };
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final levels = <int>[];

    for (var i = 83; i >= 0; i--) {
      final day = normalizedToday.subtract(Duration(days: i));
      final val = valueByDate[localDateKey(day)] ?? 0;
      if (val <= 0) {
        levels.add(0);
      } else if (habit.type == HabitType.check) {
        levels.add(3);
      } else {
        final ratio = habit.target <= 0 ? 1.0 : val / habit.target;
        if (ratio >= 1.0) {
          levels.add(3);
        } else if (ratio >= 0.6) {
          levels.add(2);
        } else {
          levels.add(1);
        }
      }
    }
    return levels;
  }

  /// Overall app streak: consecutive days with >= 1 completed habit or log.
  int calculateOverallStreak({
    required Set<String> activeDateKeys,
    required DateTime today,
  }) {
    final normalizedToday = DateTime(today.year, today.month, today.day);
    var cursor = activeDateKeys.contains(localDateKey(normalizedToday))
        ? normalizedToday
        : normalizedToday.subtract(const Duration(days: 1));
    var streak = 0;
    for (var i = 0; i < 365; i++) {
      if (activeDateKeys.contains(localDateKey(cursor))) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }
}
