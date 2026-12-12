import 'package:get_it/get_it.dart';
import 'package:mindful_mile/core/database/demo_seeder.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/features/onboarding/presentation/bloc/onboarding_cubit.dart';

void registerOnboardingFeature(GetIt sl) {
  sl.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(sl<PreferencesService>(), sl<DemoSeeder>()),
  );
}
