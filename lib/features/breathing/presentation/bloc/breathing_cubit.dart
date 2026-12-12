import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/features/breathing/domain/entities/breathing_pattern.dart';

final class BreathingState extends Equatable {
  const BreathingState({
    this.pattern = BreathingPattern.box,
    this.isRunning = true,
    this.completedCycles = 0,
  });

  final BreathingPattern pattern;
  final bool isRunning;
  final int completedCycles;

  BreathingState copyWith({
    BreathingPattern? pattern,
    bool? isRunning,
    int? completedCycles,
  }) {
    return BreathingState(
      pattern: pattern ?? this.pattern,
      isRunning: isRunning ?? this.isRunning,
      completedCycles: completedCycles ?? this.completedCycles,
    );
  }

  @override
  List<Object?> get props => [pattern, isRunning, completedCycles];
}

final class BreathingCubit extends Cubit<BreathingState> {
  BreathingCubit() : super(const BreathingState());

  void selectPattern(BreathingPattern pattern) {
    emit(state.copyWith(pattern: pattern, isRunning: true, completedCycles: 0));
  }

  void toggleRunning() {
    emit(state.copyWith(isRunning: !state.isRunning));
  }

  void reset() {
    emit(state.copyWith(isRunning: true, completedCycles: 0));
  }

  void recordCycle() {
    emit(state.copyWith(completedCycles: state.completedCycles + 1));
  }
}
