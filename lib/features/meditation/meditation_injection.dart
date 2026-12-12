import 'package:get_it/get_it.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/services/audio_player_service.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/meditation/data/datasources/meditation_local_data_source.dart';
import 'package:mindful_mile/features/meditation/data/repositories/meditation_repository_impl.dart';
import 'package:mindful_mile/features/meditation/domain/repositories/meditation_repository.dart';
import 'package:mindful_mile/features/meditation/domain/usecases/meditation_usecases.dart';
import 'package:mindful_mile/features/meditation/presentation/bloc/ambient_mixer_cubit.dart';
import 'package:mindful_mile/features/meditation/presentation/bloc/player_bloc.dart';
import 'package:mindful_mile/features/meditation/presentation/bloc/session_library_cubit.dart';
import 'package:sqflite/sqflite.dart';

void registerMeditationFeature(GetIt sl) {
  sl
    ..registerLazySingleton<MeditationLocalDataSource>(
      () => SqliteMeditationLocalDataSource(
        sl<Database>(),
        sl<DbChangeNotifier>(),
      ),
    )
    ..registerLazySingleton<MeditationRepository>(
      () => MeditationRepositoryImpl(
        sl<MeditationLocalDataSource>(),
        sl<Clock>(),
      ),
    )
    ..registerLazySingleton(() => GetSessions(sl()))
    ..registerLazySingleton(() => GetSessionById(sl()))
    ..registerLazySingleton(() => LogSessionCompletion(sl()))
    ..registerLazySingleton(() => GetTodayMindfulMinutes(sl()))
    ..registerFactory(() => SessionLibraryCubit(sl()))
    ..registerFactory(
      () => PlayerBloc(
        getSessionById: sl(),
        logCompletion: sl(),
        audioService: sl<AudioPlayerService>(),
      ),
    )
    ..registerFactory(() => AmbientMixerCubit(sl<AudioPlayerService>()));
}
