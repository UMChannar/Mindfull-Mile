import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/usecases/habits_usecases.dart';

sealed class HabitsEvent extends Equatable {
  const HabitsEvent();
  @override
  List<Object?> get props => const [];
}

final class HabitsSubscriptionRequested extends HabitsEvent {
  const HabitsSubscriptionRequested();
}

final class HabitToggled extends HabitsEvent {
  const HabitToggled(this.habitId);
  final String habitId;
  @override
  List<Object?> get props => [habitId];
}

final class HabitCountChanged extends HabitsEvent {
  const HabitCountChanged({required this.habitId, required this.delta});
  final String habitId;
  final int delta;
  @override
  List<Object?> get props => [habitId, delta];
}

final class HabitCreated extends HabitsEvent {
  const HabitCreated({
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

final class HabitDeleted extends HabitsEvent {
  const HabitDeleted(this.habitId);
  final String habitId;
  @override
  List<Object?> get props => [habitId];
}

enum HabitsStatus { initial, loading, success, empty, failure }

final class HabitsState extends Equatable {
  const HabitsState({
    this.status = HabitsStatus.initial,
    this.habits = const [],
    this.failure,
  });

  final HabitsStatus status;
  final List<HabitWithProgress> habits;
  final Failure? failure;

  HabitsState copyWith({
    HabitsStatus? status,
    List<HabitWithProgress>? habits,
    Failure? failure,
  }) {
    return HabitsState(
      status: status ?? this.status,
      habits: habits ?? this.habits,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, habits, failure];
}

final class HabitsBloc extends Bloc<HabitsEvent, HabitsState> {
  HabitsBloc({
    required this.watchHabits,
    required this.toggleHabit,
    required this.updateHabitCount,
    required this.createHabit,
    required this.deleteHabit,
  }) : super(const HabitsState()) {
    on<HabitsSubscriptionRequested>(_onSubscribe, transformer: restartable());
    on<HabitToggled>(_onToggle, transformer: sequential());
    on<HabitCountChanged>(_onCountChanged, transformer: sequential());
    on<HabitCreated>(_onCreated, transformer: droppable());
    on<HabitDeleted>(_onDeleted, transformer: droppable());
  }

  final WatchHabitsWithProgress watchHabits;
  final ToggleHabit toggleHabit;
  final UpdateHabitCount updateHabitCount;
  final CreateHabit createHabit;
  final DeleteHabit deleteHabit;

  Future<void> _onSubscribe(
    HabitsSubscriptionRequested event,
    Emitter<HabitsState> emit,
  ) async {
    emit(state.copyWith(status: HabitsStatus.loading));
    await emit.forEach<Result<List<HabitWithProgress>>>(
      watchHabits(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: value.isEmpty ? HabitsStatus.empty : HabitsStatus.success,
          habits: value,
        ),
        Err(:final failure) => state.copyWith(
          status: HabitsStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onToggle(HabitToggled event, Emitter<HabitsState> emit) async {
    final result = await toggleHabit(event.habitId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onCountChanged(
    HabitCountChanged event,
    Emitter<HabitsState> emit,
  ) async {
    final result = await updateHabitCount(
      UpdateHabitCountParams(habitId: event.habitId, delta: event.delta),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onCreated(HabitCreated event, Emitter<HabitsState> emit) async {
    final result = await createHabit(
      CreateHabitParams(
        name: event.name,
        icon: event.icon,
        type: event.type,
        target: event.target,
        unit: event.unit,
        meta: event.meta,
      ),
    );
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  Future<void> _onDeleted(HabitDeleted event, Emitter<HabitsState> emit) async {
    final result = await deleteHabit(event.habitId);
    if (result case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }
}
