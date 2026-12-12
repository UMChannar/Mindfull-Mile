import 'package:get_it/get_it.dart';
import 'package:mindful_mile/core/database/app_database.dart';
import 'package:mindful_mile/core/database/db_change_notifier.dart';
import 'package:mindful_mile/core/database/demo_seeder.dart';
import 'package:mindful_mile/core/services/audio_player_service.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/core/theme/theme_cubit.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/breathing/breathing_injection.dart';
import 'package:mindful_mile/features/habits/habits_injection.dart';
import 'package:mindful_mile/features/meditation/meditation_injection.dart';
import 'package:mindful_mile/features/mood/mood_injection.dart';
import 'package:mindful_mile/features/onboarding/onboarding_injection.dart';
import 'package:mindful_mile/features/today/today_injection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  final sharedPrefs = await SharedPreferences.getInstance();
  final database = await AppDatabase.open();

  sl
    ..registerSingleton<Clock>(const SystemClock())
    ..registerSingleton<DbChangeNotifier>(DbChangeNotifier())
    ..registerSingleton<Database>(database)
    ..registerSingleton<PreferencesService>(
      SharedPreferencesService(sharedPrefs),
    )
    ..registerLazySingleton<AudioPlayerService>(JustAudioPlayerService.new)
    ..registerSingleton<DemoSeeder>(
      DemoSeeder(
        sl<Database>(),
        sl<PreferencesService>(),
        sl<Clock>(),
        sl<DbChangeNotifier>(),
      ),
    )
    ..registerSingleton<ThemeCubit>(ThemeCubit(sl<PreferencesService>()));

  // Always ensure bundled guided sessions are present in SQLite
  await sl<DemoSeeder>().seedSessionsFromAssets();

  registerOnboardingFeature(sl);
  registerHabitsFeature(sl);
  registerBreathingFeature(sl);
  registerMoodFeature(sl);
  registerMeditationFeature(sl);
  registerTodayFeature(sl);
}
