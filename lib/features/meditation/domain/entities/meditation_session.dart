import 'package:equatable/equatable.dart';

final class MeditationSession extends Equatable {
  const MeditationSession({
    required this.id,
    required this.title,
    required this.category,
    required this.durationSec,
    required this.narrator,
    required this.audioAsset,
    required this.rings,
  });

  final String id;
  final String title;
  final String category;
  final int durationSec;
  final String narrator;
  final String audioAsset;
  final int rings;

  int get durationMinutes => (durationSec / 60).round();

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    durationSec,
    narrator,
    audioAsset,
    rings,
  ];
}

final class AmbientChannel extends Equatable {
  const AmbientChannel({
    required this.id,
    required this.label,
    required this.assetPath,
    this.volume = 0.0,
  });

  final String id;
  final String label;
  final String assetPath;
  final double volume;

  AmbientChannel copyWith({double? volume}) => AmbientChannel(
    id: id,
    label: label,
    assetPath: assetPath,
    volume: volume ?? this.volume,
  );

  @override
  List<Object?> get props => [id, label, assetPath, volume];
}
