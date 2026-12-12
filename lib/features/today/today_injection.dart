import 'package:get_it/get_it.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/today/presentation/bloc/today_bloc.dart';

void registerTodayFeature(GetIt sl) {
  sl.registerFactory<TodayBloc>(
    () => TodayBloc(
      watchHabits: sl(),
      toggleHabit: sl(),
      updateHabitCount: sl(),
      getOverallStreak: sl(),
      getSessions: sl(),
      getTodayMindfulMinutes: sl(),
      logMood: sl(),
      watchMoodEntries: sl(),
      prefs: sl<PreferencesService>(),
      clock: sl<Clock>(),
    ),
  );
}
