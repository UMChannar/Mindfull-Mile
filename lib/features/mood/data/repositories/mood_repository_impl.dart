import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/mood/data/datasources/mood_local_data_source.dart';
import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';
import 'package:mindful_mile/features/mood/domain/repositories/mood_repository.dart';
import 'package:mindful_mile/features/mood/domain/services/insights_calculator.dart';
import 'package:uuid/uuid.dart';

final class MoodRepositoryImpl implements MoodRepository {
  MoodRepositoryImpl(this._local, this._calculator, this._clock);

  final MoodLocalDataSource _local;
  final InsightsCalculator _calculator;
  final Clock _clock;
  static const Uuid _uuid = Uuid();

  @override
  Stream<Result<List<MoodEntry>>> watchMoodEntries() {
    return _local.watchChanges().asyncMap(
      (_) => guard(() async {
        final models = await _local.getEntries();
        return models.map((m) => m.toEntity()).toList();
      }),
    );
  }

  @override
  Future<Result<MoodEntry>> logMood({
    required int score,
    required List<String> tags,
    String note = '',
  }) {
    return guard(() async {
      if (score < 1 || score > 5) {
        throw const ValidationException('Mood score must be between 1 and 5.');
      }
      final now = _clock.now();
      final nowMs = now.toUtc().millisecondsSinceEpoch;
      final id = _uuid.v4();
      final dateKey = localDateKey(now);
      await _local.insertEntry(
        id: id,
        score: score,
        tags: tags,
        note: note.trim(),
        dateKey: dateKey,
        nowMs: nowMs,
      );
      return MoodEntry(
        id: id,
        score: score,
        tags: tags,
        note: note.trim(),
        dateKey: dateKey,
        createdAt: now.toUtc(),
      );
    });
  }

  @override
  Future<Result<MoodInsights>> getMoodInsights() {
    return guard(() async {
      final entries = (await _local.getEntries())
          .map((m) => m.toEntity())
          .toList();
      final medDates = await _local.getMeditationDateKeys();
      return _calculator.compute(
        entries: entries,
        meditationDateKeys: medDates,
      );
    });
  }
}
