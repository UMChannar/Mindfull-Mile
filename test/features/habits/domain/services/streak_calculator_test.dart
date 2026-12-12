import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/services/habit_scheduler.dart';
import 'package:mindful_mile/features/habits/domain/services/streak_calculator.dart';

void main() {
  const scheduler = HabitScheduler();
  const calculator = StreakCalculator(scheduler);

  Habit makeHabit({
    HabitType type = HabitType.check,
    int target = 1,
    String frequency = 'daily',
  }) {
    return Habit(
      id: 'h1',
      name: 'Quiet Sitting',
      icon: 'moon',
      type: type,
      target: target,
      unit: type == HabitType.count ? 'cups' : '',
      frequency: frequency,
      meta: 'Daily',
      sortOrder: 0,
      archived: false,
      createdAt: DateTime.utc(2026, 1, 1),
    );
  }

  HabitLog makeLog(DateTime day, {int value = 1}) {
    return HabitLog(
      id: 'log-${localDateKey(day)}',
      habitId: 'h1',
      dateKey: localDateKey(day),
      value: value,
      completedAt: day.toUtc(),
    );
  }

  group('HabitScheduler', () {
    test('daily habit is due every day', () {
      final h = makeHabit(frequency: 'daily');
      expect(scheduler.isDueOn(h, DateTime(2026, 12, 12)), isTrue);
      expect(scheduler.isDueOn(h, DateTime(2026, 12, 13)), isTrue);
    });

    test('weekdays habit skips Saturday and Sunday', () {
      final h = makeHabit(frequency: 'weekdays');
      expect(scheduler.isDueOn(h, DateTime(2026, 12, 11)), isTrue); // Fri
      expect(scheduler.isDueOn(h, DateTime(2026, 12, 12)), isFalse); // Sat
      expect(scheduler.isDueOn(h, DateTime(2026, 12, 13)), isFalse); // Sun
    });
  });

  group('StreakCalculator', () {
    test('computes consecutive current and best streak', () {
      final today = DateTime(2026, 12, 12);
      final h = makeHabit();
      final logs = [
        makeLog(today),
        makeLog(today.subtract(const Duration(days: 1))),
        makeLog(today.subtract(const Duration(days: 2))),
        makeLog(today.subtract(const Duration(days: 5))),
        makeLog(today.subtract(const Duration(days: 6))),
        makeLog(today.subtract(const Duration(days: 7))),
        makeLog(today.subtract(const Duration(days: 8))),
      ];

      final summary = calculator.calculate(habit: h, logs: logs, today: today);
      expect(summary.current, 3);
      expect(summary.best, 4);
      expect(summary.thirtyDayPercent, 23);
    });

    test('count habit only counts days meeting target', () {
      final today = DateTime(2026, 12, 12);
      final h = makeHabit(type: HabitType.count, target: 8);
      final logs = [
        makeLog(today, value: 8),
        makeLog(today.subtract(const Duration(days: 1)), value: 5),
      ];

      final summary = calculator.calculate(habit: h, logs: logs, today: today);
      expect(summary.current, 1);

      final heatmap = calculator.buildHeatmap(
        habit: h,
        logs: logs,
        today: today,
      );
      expect(heatmap.length, 84);
      expect(heatmap.last, 3); // 8/8 -> full intensity
      expect(heatmap[82], 2); // 5/8 = 62.5% -> level 2
    });

    test('skipped non-due days do not break weekday streak', () {
      // Monday Dec 14, 2026 + Friday Dec 11, 2026 -> streak 2
      final monday = DateTime(2026, 12, 14);
      final friday = DateTime(2026, 12, 11);
      final h = makeHabit(frequency: 'weekdays');

      final summary = calculator.calculate(
        habit: h,
        logs: [makeLog(monday), makeLog(friday)],
        today: monday,
      );
      expect(summary.current, 2);
    });

    test('calculates overall streak from active dates', () {
      final today = DateTime(2026, 12, 12);
      final active = {
        localDateKey(today),
        localDateKey(today.subtract(const Duration(days: 1))),
        localDateKey(today.subtract(const Duration(days: 2))),
      };
      expect(
        calculator.calculateOverallStreak(activeDateKeys: active, today: today),
        3,
      );
    });
  });
}
