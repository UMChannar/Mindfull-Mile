import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';

abstract interface class HabitsRepository {
  Stream<Result<List<HabitWithProgress>>> watchHabitsWithProgress();
  Future<Result<HabitDetailData>> getHabitDetail(String habitId);
  Future<Result<void>> toggleCheckHabit(String habitId);
  Future<Result<void>> updateCountHabit(String habitId, int delta);
  Future<Result<Habit>> createHabit({
    required String name,
    required String icon,
    required HabitType type,
    required int target,
    required String unit,
    required String meta,
  });
  Future<Result<void>> deleteHabit(String habitId);
  Future<Result<int>> getOverallStreak();
}
