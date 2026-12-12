import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/services/audio_player_service.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';

final class AmbientMixerCubit extends Cubit<List<AmbientChannel>> {
  AmbientMixerCubit(this._audio) : super(_defaultChannels);

  final AudioPlayerService _audio;

  static const List<AmbientChannel> _defaultChannels = [
    AmbientChannel(
      id: 'rain',
      label: 'Rain',
      assetPath: 'assets/audio/ambient_rain.wav',
    ),
    AmbientChannel(
      id: 'hearth',
      label: 'Hearth',
      assetPath: 'assets/audio/ambient_hearth.wav',
    ),
    AmbientChannel(
      id: 'wind',
      label: 'Wind',
      assetPath: 'assets/audio/ambient_wind.wav',
    ),
    AmbientChannel(
      id: 'brown',
      label: 'Brown',
      assetPath: 'assets/audio/ambient_brown.wav',
    ),
  ];

  Future<void> setVolume(String channelId, double volume) async {
    final clamped = volume.clamp(0.0, 1.0);
    final updated = state
        .map((c) => c.id == channelId ? c.copyWith(volume: clamped) : c)
        .toList();
    emit(updated);

    final target = updated.firstWhere((c) => c.id == channelId);
    await _audio.setAmbientVolume(target.id, target.assetPath, clamped);
  }
}
