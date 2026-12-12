import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:mindful_mile/core/utils/app_logger.dart';

abstract interface class AudioPlayerService {
  Stream<Duration> get positionStream;
  Stream<bool> get playingStream;

  Future<void> loadAsset(String assetPath, {bool loop = true});
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> stop();

  Future<void> setAmbientVolume(
    String channelId,
    String assetPath,
    double volume,
  );
  Future<void> stopAllAmbient();
  Future<void> dispose();
}

final class JustAudioPlayerService implements AudioPlayerService {
  JustAudioPlayerService() : _main = AudioPlayer();

  final AudioPlayer _main;
  final Map<String, AudioPlayer> _ambientPlayers = {};

  @override
  Stream<Duration> get positionStream => _main.positionStream;

  @override
  Stream<bool> get playingStream => _main.playingStream;

  @override
  Future<void> loadAsset(String assetPath, {bool loop = true}) async {
    try {
      await _main.setAsset(assetPath);
      await _main.setLoopMode(loop ? LoopMode.one : LoopMode.off);
    } catch (e, st) {
      AppLogger.warn('Audio asset load fallback ($assetPath): $e');
      AppLogger.debug(st.toString());
    }
  }

  @override
  Future<void> play() async {
    try {
      // just_audio's play() Future only completes when playback stops; fire-and-forget.
      unawaited(_main.play());
    } catch (e) {
      AppLogger.warn('Audio play error: $e');
    }
  }

  @override
  Future<void> pause() async {
    try {
      await _main.pause();
    } catch (e) {
      AppLogger.warn('Audio pause error: $e');
    }
  }

  @override
  Future<void> seek(Duration position) async {
    try {
      await _main.seek(position);
    } catch (e) {
      AppLogger.warn('Audio seek error: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _main.stop();
    } catch (e) {
      AppLogger.warn('Audio stop error: $e');
    }
  }

  @override
  Future<void> setAmbientVolume(
    String channelId,
    String assetPath,
    double volume,
  ) async {
    try {
      final clamped = volume.clamp(0.0, 1.0);
      var player = _ambientPlayers[channelId];
      if (clamped <= 0.01) {
        if (player != null) {
          await player.pause();
          await player.setVolume(0);
        }
        return;
      }
      if (player == null) {
        player = AudioPlayer();
        _ambientPlayers[channelId] = player;
        await player.setAsset(assetPath);
        await player.setLoopMode(LoopMode.one);
      }
      await player.setVolume(clamped);
      if (!player.playing) {
        unawaited(player.play());
      }
    } catch (e) {
      AppLogger.warn('Ambient mixer error ($channelId): $e');
    }
  }

  @override
  Future<void> stopAllAmbient() async {
    for (final p in _ambientPlayers.values) {
      try {
        await p.pause();
      } catch (_) {}
    }
  }

  @override
  Future<void> dispose() async {
    await _main.dispose();
    for (final p in _ambientPlayers.values) {
      await p.dispose();
    }
    _ambientPlayers.clear();
  }
}
