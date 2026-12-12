import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/usecases/habits_usecases.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/domain/usecases/meditation_usecases.dart';
import 'package:mindful_mile/features/mood/domain/usecases/mood_usecases.dart';

sealed class TodayEvent extends Equatable {
  const TodayEvent();
  @override
  List<Object?> get props => const [];
}

final class TodaySubscriptionRequested extends TodayEvent {
  const TodaySubscriptionRequested();
}

final class TodayHabitToggled extends TodayEvent {
  const TodayHabitToggled(this.habitId);
  final String habitId;
  @override
  List<Object?> get props => [habitId];
}

final class TodayHabitCountChanged extends TodayEvent {
  const TodayHabitCountChanged({required this.habitId, required this.delta});
  final String habitId;
  final int delta;
  @override
  List<Object?> get props => [habitId, delta];
}

final class TodayQuickMoodLogged extends TodayEvent {
  const TodayQuickMoodLogged(this.score);
  final int score;
  @override
  List<Object?> get props => [score];
}

enum TodayStatus { initial, loading, success, failure }

final class TodayState extends Equatable {
  const TodayState({
    this.status = TodayStatus.initial,
    this.userName = 'Lukas',
    this.habits = const [],
    this.overallStreak = 0,
    this.mindfulMinutesToday = 0,
    this.todayMoodScore,
    this.recommendedSession,
    this.failure,
  });

  final TodayStatus status;
  final String userName;
  final List<HabitWithProgress> habits;
  final int overallStreak;
  final int mindfulMinutesToday;
  final int? todayMoodScore;
  final MeditationSession? recommendedSession;
  final Failure? failure;

  int get completedCount => habits.where((h) => h.isCompleted).length;
  double get completionRatio =>
      habits.isEmpty ? 0 : completedCount / habits.length;

  TodayState copyWith({
    TodayStatus? status,
    String? userName,
    List<HabitWithProgress>? habits,
    int? overallStreak,
    int? mindfulMinutesToday,
    int? todayMoodScore,
    MeditationSession? recommendedSession,
    Failure? failure,
  }) {
    return TodayState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      habits: habits ?? this.habits,
      overallStreak: overallStreak ?? this.overallStreak,
      mindfulMinutesToday: mindfulMinutesToday ?? this.mindfulMinutesToday,
      todayMoodScore: todayMoodScore ?? this.todayMoodScore,
      recommendedSession: recommendedSession ?? this.recommendedSession,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    userName,
    habits,
    overallStreak,
    mindfulMinutesToday,
    todayMoodScore,
    recommendedSession,
    failure,
  ];
}

final class TodayBloc extends Bloc<TodayEvent, TodayState> {
  TodayBloc({
    required this.watchHabits,
    required this.toggleHabit,
    required this.updateHabitCount,
    required this.getOverallStreak,
    required this.getSessions,
    required this.getTodayMindfulMinutes,
    required this.logMood,
    required this.watchMoodEntries,
    required this.prefs,
    required this.clock,
  }) : super(TodayState(userName: prefs.userName)) {
    on<TodaySubscriptionRequested>(_onSubscribe, transformer: restartable());
    on<TodayHabitToggled>(_onToggle, transformer: sequential());
    on<TodayHabitCountChanged>(_onCountChanged, transformer: sequential());
    on<TodayQuickMoodLogged>(_onQuickMood, transformer: droppable());
  }

  final WatchHabitsWithProgress watchHabits;
  final ToggleHabit toggleHabit;
  final UpdateHabitCount updateHabitCount;
  final GetOverallStreak getOverallStreak;
  final GetSessions getSessions;
  final GetTodayMindfulMinutes getTodayMindfulMinutes;
  final LogMood logMood;
  final WatchMoodEntries watchMoodEntries;
  final PreferencesService prefs;
  final Clock clock;

  Future<void> _onSubscribe(
    TodaySubscriptionRequested event,
    Emitter<TodayState> emit,
  ) async {
    emit(state.copyWith(status: TodayStatus.loading, userName: prefs.userName));

    final sessionsRes = await getSessions(const NoParams());
    final recommended = switch (sessionsRes) {
      Ok(:final value) when value.isNotEmpty => value.first,
      _ => null,
    };

    final minutesRes = await getTodayMindfulMinutes(const NoParams());
    final streakRes = await getOverallStreak(const NoParams());
    final moodFirst = await watchMoodEntries(const NoParams()).first;
    final todayKey = localDateKey(clock.now());
    int? todayMood;
    if (moodFirst case Ok(:final value)) {
      final hit = value.where((m) => m.dateKey == todayKey).firstOrNull;
      todayMood = hit?.score;
    }

    emit(
      state.copyWith(
        recommendedSession: recommended,
        mindfulMinutesToday: minutesRes is Ok<int> ? minutesRes.value : 0,
        overallStreak: streakRes is Ok<int> ? streakRes.value : 0,
        todayMoodScore: todayMood,
      ),
    );

    await emit.forEach<Result<List<HabitWithProgress>>>(
      watchHabits(const NoParams()),
      onData: (result) => switch (result) {
        Ok(:final value) => state.copyWith(
          status: TodayStatus.success,
          habits: value,
        ),
        Err(:final failure) => state.copyWith(
          status: TodayStatus.failure,
          failure: failure,
        ),
      },
    );
  }

  Future<void> _onToggle(
    TodayHabitToggled event,
    Emitter<TodayState> emit,
  ) async {
    await toggleHabit(event.habitId);
    final streakRes = await getOverallStreak(const NoParams());
    if (streakRes case Ok(:final value)) {
      emit(state.copyWith(overallStreak: value));
    }
  }

  Future<void> _onCountChanged(
    TodayHabitCountChanged event,
    Emitter<TodayState> emit,
  ) async {
    await updateHabitCount(
      UpdateHabitCountParams(habitId: event.habitId, delta: event.delta),
    );
  }

  Future<void> _onQuickMood(
    TodayQuickMoodLogged event,
    Emitter<TodayState> emit,
  ) async {
    final res = await logMood(LogMoodParams(score: event.score));
    if (res is Ok) {
      emit(state.copyWith(todayMoodScore: event.score));
    }
  }
}
