import 'package:equatable/equatable.dart';

enum HabitType { check, count }

final class Habit extends Equatable {
  const Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    required this.target,
    required this.unit,
    required this.frequency,
    required this.meta,
    required this.sortOrder,
    required this.archived,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String icon;
  final HabitType type;
  final int target;
  final String unit;
  final String frequency;
  final String meta;
  final int sortOrder;
  final bool archived;
  final DateTime createdAt;

  Habit copyWith({
    String? name,
    String? icon,
    HabitType? type,
    int? target,
    String? unit,
    String? frequency,
    String? meta,
    int? sortOrder,
    bool? archived,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      target: target ?? this.target,
      unit: unit ?? this.unit,
      frequency: frequency ?? this.frequency,
      meta: meta ?? this.meta,
      sortOrder: sortOrder ?? this.sortOrder,
      archived: archived ?? this.archived,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    type,
    target,
    unit,
    frequency,
    meta,
    sortOrder,
    archived,
    createdAt,
  ];
}

final class HabitLog extends Equatable {
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.value,
    required this.completedAt,
  });

  final String id;
  final String habitId;
  final String dateKey;
  final int value;
  final DateTime completedAt;

  @override
  List<Object?> get props => [id, habitId, dateKey, value, completedAt];
}

final class HabitWithProgress extends Equatable {
  const HabitWithProgress({
    required this.habit,
    required this.todayValue,
    required this.currentStreak,
    required this.bestStreak,
  });

  final Habit habit;
  final int todayValue;
  final int currentStreak;
  final int bestStreak;

  bool get isCompleted => habit.type == HabitType.check
      ? todayValue >= 1
      : todayValue >= habit.target;

  double get progress => habit.target <= 0
      ? (isCompleted ? 1 : 0)
      : (todayValue / habit.target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [habit, todayValue, currentStreak, bestStreak];
}

final class HabitDetailData extends Equatable {
  const HabitDetailData({
    required this.habit,
    required this.currentStreak,
    required this.bestStreak,
    required this.thirtyDayPercent,
    required this.heatmapLevels,
  });

  final Habit habit;
  final int currentStreak;
  final int bestStreak;
  final int thirtyDayPercent;

  /// 84 entries (12 weeks), oldest -> today, each 0..3.
  final List<int> heatmapLevels;

  @override
  List<Object?> get props => [
    habit,
    currentStreak,
    bestStreak,
    thirtyDayPercent,
    heatmapLevels,
  ];
}
