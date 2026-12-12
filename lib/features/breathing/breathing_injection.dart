import 'package:get_it/get_it.dart';
import 'package:mindful_mile/features/breathing/presentation/bloc/breathing_cubit.dart';

void registerBreathingFeature(GetIt sl) {
  sl.registerFactory<BreathingCubit>(BreathingCubit.new);
}
