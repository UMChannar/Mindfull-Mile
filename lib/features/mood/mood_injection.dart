import 'package:get_it/get_it.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/mood/data/datasources/mood_local_data_source.dart';
import 'package:mindful_mile/features/mood/data/repositories/mood_repository_impl.dart';
import 'package:mindful_mile/features/mood/domain/repositories/mood_repository.dart';
import 'package:mindful_mile/features/mood/domain/services/insights_calculator.dart';
import 'package:mindful_mile/features/mood/domain/usecases/mood_usecases.dart';
import 'package:mindful_mile/features/mood/presentation/bloc/mood_bloc.dart';
import 'package:sqflite/sqflite.dart';

void registerMoodFeature(GetIt sl) {
  sl
    ..registerLazySingleton<InsightsCalculator>(
      () => const InsightsCalculator(),
    )
    ..registerLazySingleton<MoodLocalDataSource>(
      () => SqliteMoodLocalDataSource(sl<Database>(), sl<DbChangeNotifier>()),
    )
    ..registerLazySingleton<MoodRepository>(
      () => MoodRepositoryImpl(
        sl<MoodLocalDataSource>(),
        sl<InsightsCalculator>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton(() => WatchMoodEntries(sl()))
    ..registerLazySingleton(() => LogMood(sl()))
    ..registerLazySingleton(() => GetMoodInsights(sl()))
    ..registerFactory(
      () => MoodBloc(
        watchMoodEntries: sl(),
        logMood: sl(),
        getMoodInsights: sl(),
      ),
    );
}
