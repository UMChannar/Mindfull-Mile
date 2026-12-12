import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';

final class InsightsCalculator {
  const InsightsCalculator();

  MoodInsights compute({
    required List<MoodEntry> entries,
    required Set<String> meditationDateKeys,
  }) {
    if (entries.isEmpty) {
      return const MoodInsights(
        averageScore: 0,
        meditationLiftPercent: null,
        dailyAverageByDate: {},
      );
    }

    final grouped = <String, List<int>>{};
    var sumAll = 0;
    for (final e in entries) {
      sumAll += e.score;
      (grouped[e.dateKey] ??= []).add(e.score);
    }

    final dailyAvg = <String, double>{
      for (final entry in grouped.entries)
        entry.key: entry.value.reduce((a, b) => a + b) / entry.value.length,
    };

    final withMed = <double>[];
    final withoutMed = <double>[];
    for (final entry in dailyAvg.entries) {
      if (meditationDateKeys.contains(entry.key)) {
        withMed.add(entry.value);
      } else {
        withoutMed.add(entry.value);
      }
    }

    int? liftPct;
    if (withMed.isNotEmpty && withoutMed.isNotEmpty) {
      final avgWith = withMed.reduce((a, b) => a + b) / withMed.length;
      final avgWithout = withoutMed.reduce((a, b) => a + b) / withoutMed.length;
      if (avgWithout > 0) {
        liftPct = (((avgWith - avgWithout) / avgWithout) * 100).round();
      }
    }

    return MoodInsights(
      averageScore: sumAll / entries.length,
      meditationLiftPercent: liftPct,
      dailyAverageByDate: dailyAvg,
    );
  }
}
