import 'package:equatable/equatable.dart';

final class MoodEntry extends Equatable {
  const MoodEntry({
    required this.id,
    required this.score,
    required this.tags,
    required this.note,
    required this.dateKey,
    required this.createdAt,
  });

  final String id;
  final int score;
  final List<String> tags;
  final String note;
  final String dateKey;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, score, tags, note, dateKey, createdAt];
}

final class MoodInsights extends Equatable {
  const MoodInsights({
    required this.averageScore,
    required this.meditationLiftPercent,
    required this.dailyAverageByDate,
  });

  final double averageScore;
  final int? meditationLiftPercent;
  final Map<String, double> dailyAverageByDate;

  @override
  List<Object?> get props => [
    averageScore,
    meditationLiftPercent,
    dailyAverageByDate,
  ];
}
