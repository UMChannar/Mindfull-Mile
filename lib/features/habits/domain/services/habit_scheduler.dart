import 'package:mindful_mile/features/habits/domain/entities/habit.dart';

/// Pure Dart scheduler determining whether a habit is due on a local date.
final class HabitScheduler {
  const HabitScheduler();

  bool isDueOn(Habit habit, DateTime date) {
    final freq = habit.frequency.trim().toLowerCase();
    if (freq == 'daily' || freq.isEmpty) return true;
    if (freq == 'weekdays') {
      return date.weekday >= DateTime.monday && date.weekday <= DateTime.friday;
    }
    if (freq == 'weekends') {
      return date.weekday == DateTime.saturday ||
          date.weekday == DateTime.sunday;
    }
    // Comma-separated weekday numbers (1=Mon .. 7=Sun)
    final days = freq
        .split(',')
        .map((s) => int.tryParse(s.trim()))
        .whereType<int>()
        .toSet();
    if (days.isEmpty) return true;
    return days.contains(date.weekday);
  }
}
