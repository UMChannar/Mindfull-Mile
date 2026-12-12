import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';

abstract interface class MoodRepository {
  Stream<Result<List<MoodEntry>>> watchMoodEntries();
  Future<Result<MoodEntry>> logMood({
    required int score,
    required List<String> tags,
    String note = '',
  });
  Future<Result<MoodInsights>> getMoodInsights();
}
