import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/domain/usecases/habits_usecases.dart';
import 'package:mindful_mile/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:mocktail/mocktail.dart';

final class _MockWatchHabits extends Mock implements WatchHabitsWithProgress {}

final class _MockToggleHabit extends Mock implements ToggleHabit {}

final class _MockUpdateCount extends Mock implements UpdateHabitCount {}

final class _MockCreateHabit extends Mock implements CreateHabit {}

final class _MockDeleteHabit extends Mock implements DeleteHabit {}

void main() {
  late _MockWatchHabits watchHabits;
  late _MockToggleHabit toggleHabit;
  late _MockUpdateCount updateCount;
  late _MockCreateHabit createHabit;
  late _MockDeleteHabit deleteHabit;

  final sampleHabit = HabitWithProgress(
    habit: Habit(
      id: 'h1',
      name: 'Quiet Sitting',
      icon: 'moon',
      type: HabitType.check,
      target: 1,
      unit: '',
      frequency: 'daily',
      meta: 'Daily',
      sortOrder: 0,
      archived: false,
      createdAt: DateTime.utc(2026, 12, 12),
    ),
    todayValue: 1,
    currentStreak: 5,
    bestStreak: 10,
  );

  setUpAll(() {
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    watchHabits = _MockWatchHabits();
    toggleHabit = _MockToggleHabit();
    updateCount = _MockUpdateCount();
    createHabit = _MockCreateHabit();
    deleteHabit = _MockDeleteHabit();
  });

  HabitsBloc buildBloc() => HabitsBloc(
    watchHabits: watchHabits,
    toggleHabit: toggleHabit,
    updateHabitCount: updateCount,
    createHabit: createHabit,
    deleteHabit: deleteHabit,
  );

  blocTest<HabitsBloc, HabitsState>(
    'emits loading then success when habits stream emits data',
    build: () {
      when(() => watchHabits(any()))
          .thenAnswer((_) => Stream.value(Ok([sampleHabit])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const HabitsSubscriptionRequested()),
    expect: () => [
      const HabitsState(status: HabitsStatus.loading),
      HabitsState(status: HabitsStatus.success, habits: [sampleHabit]),
    ],
  );

  blocTest<HabitsBloc, HabitsState>(
    'emits loading then empty when habits list is empty',
    build: () {
      when(() => watchHabits(any()))
          .thenAnswer((_) => Stream.value(const Ok([])));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const HabitsSubscriptionRequested()),
    expect: () => [
      const HabitsState(status: HabitsStatus.loading),
      const HabitsState(status: HabitsStatus.empty),
    ],
  );

  blocTest<HabitsBloc, HabitsState>(
    'emits failure when stream emits Err',
    build: () {
      when(
        () => watchHabits(any()),
      ).thenAnswer((_) => Stream.value(const Err(CacheFailure('db failed'))));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const HabitsSubscriptionRequested()),
    expect: () => [
      const HabitsState(status: HabitsStatus.loading),
      const HabitsState(
        status: HabitsStatus.failure,
        failure: CacheFailure('db failed'),
      ),
    ],
  );
}
