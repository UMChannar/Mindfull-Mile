import 'package:get_it/get_it.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/habits/data/datasources/habits_local_data_source.dart';
import 'package:mindful_mile/features/habits/data/repositories/habits_repository_impl.dart';
import 'package:mindful_mile/features/habits/domain/repositories/habits_repository.dart';
import 'package:mindful_mile/features/habits/domain/services/habit_scheduler.dart';
import 'package:mindful_mile/features/habits/domain/services/streak_calculator.dart';
import 'package:mindful_mile/features/habits/domain/usecases/habits_usecases.dart';
import 'package:mindful_mile/features/habits/presentation/bloc/habit_detail_cubit.dart';
import 'package:mindful_mile/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:sqflite/sqflite.dart';

void registerHabitsFeature(GetIt sl) {
  sl
    ..registerLazySingleton<HabitScheduler>(() => const HabitScheduler())
    ..registerLazySingleton<StreakCalculator>(
      () => StreakCalculator(sl<HabitScheduler>()),
    )
    ..registerLazySingleton<HabitsLocalDataSource>(
      () => SqliteHabitsLocalDataSource(sl<Database>(), sl<DbChangeNotifier>()),
    )
    ..registerLazySingleton<HabitsRepository>(
      () => HabitsRepositoryImpl(
        sl<HabitsLocalDataSource>(),
        sl<StreakCalculator>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton(() => WatchHabitsWithProgress(sl()))
    ..registerLazySingleton(() => GetHabitDetail(sl()))
    ..registerLazySingleton(() => ToggleHabit(sl()))
    ..registerLazySingleton(() => UpdateHabitCount(sl()))
    ..registerLazySingleton(() => CreateHabit(sl()))
    ..registerLazySingleton(() => DeleteHabit(sl()))
    ..registerLazySingleton(() => GetOverallStreak(sl()))
    ..registerFactory(
      () => HabitsBloc(
        watchHabits: sl(),
        toggleHabit: sl(),
        updateHabitCount: sl(),
        createHabit: sl(),
        deleteHabit: sl(),
      ),
    )
    ..registerFactory(() => HabitDetailCubit(sl(), sl()));
}
