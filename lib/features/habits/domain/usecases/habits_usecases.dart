import 'package:equatable/equatable.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/repositories/habits_repository.dart';

class WatchHabitsWithProgress
    implements StreamUseCase<List<HabitWithProgress>, NoParams> {
  const WatchHabitsWithProgress(this._repo);
  final HabitsRepository _repo;

  @override
  Stream<Result<List<HabitWithProgress>>> call(NoParams params) =>
      _repo.watchHabitsWithProgress();
}

class GetHabitDetail implements UseCase<HabitDetailData, String> {
  const GetHabitDetail(this._repo);
  final HabitsRepository _repo;

  @override
  Future<Result<HabitDetailData>> call(String habitId) =>
      _repo.getHabitDetail(habitId);
}

class ToggleHabit implements UseCase<void, String> {
  const ToggleHabit(this._repo);
  final HabitsRepository _repo;

  @override
  Future<Result<void>> call(String habitId) => _repo.toggleCheckHabit(habitId);
}

class UpdateHabitCountParams extends Equatable {
  const UpdateHabitCountParams({required this.habitId, required this.delta});
  final String habitId;
  final int delta;

  @override
  List<Object?> get props => [habitId, delta];
}

class UpdateHabitCount implements UseCase<void, UpdateHabitCountParams> {
  const UpdateHabitCount(this._repo);
  final HabitsRepository _repo;

  @override
  Future<Result<void>> call(UpdateHabitCountParams params) =>
      _repo.updateCountHabit(params.habitId, params.delta);
}

class CreateHabitParams extends Equatable {
  const CreateHabitParams({
    required this.name,
    required this.icon,
    required this.type,
    required this.target,
    required this.unit,
    required this.meta,
  });

  final String name;
  final String icon;
  final HabitType type;
  final int target;
  final String unit;
  final String meta;

  @override
  List<Object?> get props => [name, icon, type, target, unit, meta];
}

class CreateHabit implements UseCase<Habit, CreateHabitParams> {
  const CreateHabit(this._repo);
  final HabitsRepository _repo;

  @override
  Future<Result<Habit>> call(CreateHabitParams params) => _repo.createHabit(
    name: params.name,
    icon: params.icon,
    type: params.type,
    target: params.target,
    unit: params.unit,
    meta: params.meta,
  );
}

class DeleteHabit implements UseCase<void, String> {
  const DeleteHabit(this._repo);
  final HabitsRepository _repo;

  @override
  Future<Result<void>> call(String habitId) => _repo.deleteHabit(habitId);
}

class GetOverallStreak implements UseCase<int, NoParams> {
  const GetOverallStreak(this._repo);
  final HabitsRepository _repo;

  @override
  Future<Result<int>> call(NoParams params) => _repo.getOverallStreak();
}
