import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';
import 'package:mindful_mile/features/mood/domain/usecases/mood_usecases.dart';

sealed class MoodEvent extends Equatable {
  const MoodEvent();
  @override
  List<Object?> get props => const [];
}

final class MoodSubscriptionRequested extends MoodEvent {
  const MoodSubscriptionRequested();
}

final class MoodScoreSelected extends MoodEvent {
  const MoodScoreSelected(this.score);
  final int score;
  @override
  List<Object?> get props => [score];
}

final class MoodTagToggled extends MoodEvent {
  const MoodTagToggled(this.tag);
  final String tag;
  @override
  List<Object?> get props => [tag];
}

final class MoodRangeChanged extends MoodEvent {
  const MoodRangeChanged(this.days);
  final int days;
  @override
  List<Object?> get props => [days];
}

final class MoodEntrySubmitted extends MoodEvent {
  const MoodEntrySubmitted({this.note = ''});
  final String note;
  @override
  List<Object?> get props => [note];
}

enum MoodStatus { initial, loading, success, empty, failure }

final class MoodState extends Equatable {
  const MoodState({
    this.status = MoodStatus.initial,
    this.entries = const [],
    this.insights = const MoodInsights(
      averageScore: 0,
      meditationLiftPercent: null,
      dailyAverageByDate: {},
    ),
    this.selectedScore = 4,
    this.selectedTags = const {'Sleep', 'Walk'},
    this.rangeDays = 7,
    this.justSaved = false,
    this.failure,
  });

  final MoodStatus status;
  final List<MoodEntry> entries;
  final MoodInsights insights;
  final int selectedScore;
  final Set<String> selectedTags;
  final int rangeDays;
  final bool justSaved;
  final Failure? failure;

  MoodState copyWith({
    MoodStatus? status,
    List<MoodEntry>? entries,
    MoodInsights? insights,
    int? selectedScore,
    Set<String>? selectedTags,
    int? rangeDays,
    bool? justSaved,
    Failure? failure,
  }) {
    return MoodState(
      status: status ?? this.status,
      entries: entries ?? this.entries,
      insights: insights ?? this.insights,
      selectedScore: selectedScore ?? this.selectedScore,
      selectedTags: selectedTags ?? this.selectedTags,
      rangeDays: rangeDays ?? this.rangeDays,
      justSaved: justSaved ?? false,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    entries,
    insights,
    selectedScore,
    selectedTags,
    rangeDays,
    justSaved,
    failure,
  ];
}

final class MoodBloc extends Bloc<MoodEvent, MoodState> {
  MoodBloc({
    required this.watchMoodEntries,
    required this.logMood,
    required this.getMoodInsights,
  }) : super(const MoodState()) {
    on<MoodSubscriptionRequested>(_onSubscribe, transformer: restartable());
    on<MoodScoreSelected>(
      (e, emit) => emit(state.copyWith(selectedScore: e.score)),
    );
    on<MoodTagToggled>(_onTagToggled);
    on<MoodRangeChanged>((e, emit) => emit(state.copyWith(rangeDays: e.days)));
    on<MoodEntrySubmitted>(_onSubmitted, transformer: droppable());
  }

  final WatchMoodEntries watchMoodEntries;
  final LogMood logMood;
  final GetMoodInsights getMoodInsights;

  Future<void> _onSubscribe(
    MoodSubscriptionRequested event,
    Emitter<MoodState> emit,
  ) async {
    emit(state.copyWith(status: MoodStatus.loading));
    await emit.forEach<Result<List<MoodEntry>>>(
      watchMoodEntries(const NoParams()),
      onData: (result) {
        switch (result) {
          case Ok(:final value):
            _refreshInsights();
            return state.copyWith(
              status: value.isEmpty ? MoodStatus.empty : MoodStatus.success,
              entries: value,
            );
          case Err(:final failure):
            return state.copyWith(status: MoodStatus.failure, failure: failure);
        }
      },
    );
  }

  Future<void> _refreshInsights() async {
    final res = await getMoodInsights(const NoParams());
    if (res case Ok(:final value)) {
      if (!isClosed) {
        // ignore: invalid_use_of_visible_for_testing_member
        emit(state.copyWith(insights: value));
      }
    }
  }

  void _onTagToggled(MoodTagToggled event, Emitter<MoodState> emit) {
    final next = Set<String>.from(state.selectedTags);
    if (next.contains(event.tag)) {
      next.remove(event.tag);
    } else {
      next.add(event.tag);
    }
    emit(state.copyWith(selectedTags: next));
  }

  Future<void> _onSubmitted(
    MoodEntrySubmitted event,
    Emitter<MoodState> emit,
  ) async {
    final result = await logMood(
      LogMoodParams(
        score: state.selectedScore,
        tags: state.selectedTags.toList(),
        note: event.note,
      ),
    );
    switch (result) {
      case Ok():
        final ins = await getMoodInsights(const NoParams());
        emit(
          state.copyWith(
            insights: ins is Ok<MoodInsights> ? ins.value : state.insights,
            justSaved: true,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }
}
