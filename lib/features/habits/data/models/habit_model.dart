import 'package:mindful_mile/features/habits/domain/entities/habit.dart';

final class HabitModel {
  const HabitModel({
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
    required this.createdAtMs,
  });

  factory HabitModel.fromMap(Map<String, Object?> map) {
    return HabitModel(
      id: map['id']! as String,
      name: map['name']! as String,
      icon: map['icon']! as String,
      type: (map['type']! as String) == 'count'
          ? HabitType.count
          : HabitType.check,
      target: map['target']! as int,
      unit: map['unit']! as String,
      frequency: map['frequency']! as String,
      meta: map['meta']! as String,
      sortOrder: map['sort_order']! as int,
      archived: (map['archived']! as int) == 1,
      createdAtMs: map['created_at']! as int,
    );
  }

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
  final int createdAtMs;

  Habit toEntity() => Habit(
    id: id,
    name: name,
    icon: icon,
    type: type,
    target: target,
    unit: unit,
    frequency: frequency,
    meta: meta,
    sortOrder: sortOrder,
    archived: archived,
    createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
  );
}

final class HabitLogModel {
  const HabitLogModel({
    required this.id,
    required this.habitId,
    required this.dateKey,
    required this.value,
    required this.completedAtMs,
  });

  factory HabitLogModel.fromMap(Map<String, Object?> map) {
    return HabitLogModel(
      id: map['id']! as String,
      habitId: map['habit_id']! as String,
      dateKey: map['date']! as String,
      value: map['value']! as int,
      completedAtMs: map['completed_at']! as int,
    );
  }

  final String id;
  final String habitId;
  final String dateKey;
  final int value;
  final int completedAtMs;

  HabitLog toEntity() => HabitLog(
    id: id,
    habitId: habitId,
    dateKey: dateKey,
    value: value,
    completedAt: DateTime.fromMillisecondsSinceEpoch(
      completedAtMs,
      isUtc: true,
    ),
  );
}
