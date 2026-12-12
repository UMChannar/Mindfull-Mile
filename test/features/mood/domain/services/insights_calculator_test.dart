import 'package:flutter_test/flutter_test.dart';
import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';
import 'package:mindful_mile/features/mood/domain/services/insights_calculator.dart';

void main() {
  const calculator = InsightsCalculator();

  MoodEntry entry(String dateKey, int score) => MoodEntry(
    id: 'm-$dateKey-$score',
    score: score,
    tags: const ['Sleep'],
    note: '',
    dateKey: dateKey,
    createdAt: DateTime.utc(2026, 12, 12),
  );

  test('computes average score and meditation lift percent', () {
    final insights = calculator.compute(
      entries: [
        entry('2026-12-10', 3),
        entry('2026-12-11', 5),
        entry('2026-12-12', 4),
      ],
      meditationDateKeys: {'2026-12-11', '2026-12-12'},
    );

    expect(insights.averageScore, closeTo(4.0, 0.001));
    // With med avg = 4.5, without = 3.0 -> +50%
    expect(insights.meditationLiftPercent, 50);
  });

  test('returns empty insights when no entries exist', () {
    final insights = calculator.compute(
      entries: const [],
      meditationDateKeys: const {},
    );
    expect(insights.averageScore, 0);
    expect(insights.meditationLiftPercent, isNull);
  });
}
