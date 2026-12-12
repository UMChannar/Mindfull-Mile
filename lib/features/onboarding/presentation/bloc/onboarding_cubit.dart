import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/database/demo_seeder.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';

enum OnboardingStatus { editing, saving, completed }

final class OnboardingState extends Equatable {
  const OnboardingState({
    this.step = 0,
    this.selectedGoals = const {'Stillness', 'Daily Rituals'},
    this.reminderTime = '08:00',
    this.status = OnboardingStatus.editing,
  });

  final int step;
  final Set<String> selectedGoals;
  final String reminderTime;
  final OnboardingStatus status;

  OnboardingState copyWith({
    int? step,
    Set<String>? selectedGoals,
    String? reminderTime,
    OnboardingStatus? status,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      selectedGoals: selectedGoals ?? this.selectedGoals,
      reminderTime: reminderTime ?? this.reminderTime,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [step, selectedGoals, reminderTime, status];
}

final class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._prefs, this._seeder) : super(const OnboardingState());

  final PreferencesService _prefs;
  final DemoSeeder _seeder;

  void nextStep() {
    if (state.step < 2) {
      emit(state.copyWith(step: state.step + 1));
    }
  }

  void previousStep() {
    if (state.step > 0) {
      emit(state.copyWith(step: state.step - 1));
    }
  }

  void toggleGoal(String goal) {
    final next = Set<String>.from(state.selectedGoals);
    if (next.contains(goal)) {
      if (next.length > 1) next.remove(goal);
    } else {
      next.add(goal);
    }
    emit(state.copyWith(selectedGoals: next));
  }

  void selectReminderTime(String time) {
    emit(state.copyWith(reminderTime: time));
  }

  Future<void> completeOnboarding() async {
    emit(state.copyWith(status: OnboardingStatus.saving));
    await _prefs.setSelectedGoals(state.selectedGoals.toList());
    await _prefs.setReminderTime(state.reminderTime);
    await _seeder.seedStarterDataIfNeeded();
    await _prefs.setOnboardingSeen(true);
    emit(state.copyWith(status: OnboardingStatus.completed));
  }
}
