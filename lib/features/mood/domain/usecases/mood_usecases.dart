import 'package:equatable/equatable.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/mood/domain/entities/mood_entry.dart';
import 'package:mindful_mile/features/mood/domain/repositories/mood_repository.dart';

final class WatchMoodEntries
    implements StreamUseCase<List<MoodEntry>, NoParams> {
  const WatchMoodEntries(this._repo);
  final MoodRepository _repo;

  @override
  Stream<Result<List<MoodEntry>>> call(NoParams params) =>
      _repo.watchMoodEntries();
}

final class LogMoodParams extends Equatable {
  const LogMoodParams({
    required this.score,
    this.tags = const [],
    this.note = '',
  });

  final int score;
  final List<String> tags;
  final String note;

  @override
  List<Object?> get props => [score, tags, note];
}

final class LogMood implements UseCase<MoodEntry, LogMoodParams> {
  const LogMood(this._repo);
  final MoodRepository _repo;

  @override
  Future<Result<MoodEntry>> call(LogMoodParams params) =>
      _repo.logMood(score: params.score, tags: params.tags, note: params.note);
}

final class GetMoodInsights implements UseCase<MoodInsights, NoParams> {
  const GetMoodInsights(this._repo);
  final MoodRepository _repo;

  @override
  Future<Result<MoodInsights>> call(NoParams params) => _repo.getMoodInsights();
}
