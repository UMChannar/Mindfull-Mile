import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/usecases/habits_usecases.dart';

enum HabitDetailStatus { initial, loading, success, failure }

final class HabitDetailState extends Equatable {
  const HabitDetailState({
    this.status = HabitDetailStatus.initial,
    this.detail,
    this.failure,
  });

  final HabitDetailStatus status;
  final HabitDetailData? detail;
  final Failure? failure;

  HabitDetailState copyWith({
    HabitDetailStatus? status,
    HabitDetailData? detail,
    Failure? failure,
  }) {
    return HabitDetailState(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, detail, failure];
}

final class HabitDetailCubit extends Cubit<HabitDetailState> {
  HabitDetailCubit(this._getHabitDetail, this._deleteHabit)
    : super(const HabitDetailState());

  final GetHabitDetail _getHabitDetail;
  final DeleteHabit _deleteHabit;

  Future<void> load(String habitId) async {
    emit(state.copyWith(status: HabitDetailStatus.loading));
    final result = await _getHabitDetail(habitId);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: HabitDetailStatus.success, detail: value));
      case Err(:final failure):
        emit(
          state.copyWith(status: HabitDetailStatus.failure, failure: failure),
        );
    }
  }

  Future<bool> delete(String habitId) async {
    final result = await _deleteHabit(habitId);
    return result is Ok<void>;
  }
}
