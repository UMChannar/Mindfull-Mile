import 'package:equatable/equatable.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/domain/repositories/meditation_repository.dart';

final class GetSessions implements UseCase<List<MeditationSession>, NoParams> {
  const GetSessions(this._repo);
  final MeditationRepository _repo;

  @override
  Future<Result<List<MeditationSession>>> call(NoParams params) =>
      _repo.getSessions();
}

final class GetSessionById implements UseCase<MeditationSession, String> {
  const GetSessionById(this._repo);
  final MeditationRepository _repo;

  @override
  Future<Result<MeditationSession>> call(String sessionId) =>
      _repo.getSessionById(sessionId);
}

final class LogSessionCompletionParams extends Equatable {
  const LogSessionCompletionParams({
    required this.sessionId,
    required this.minutes,
  });

  final String sessionId;
  final int minutes;

  @override
  List<Object?> get props => [sessionId, minutes];
}

final class LogSessionCompletion
    implements UseCase<void, LogSessionCompletionParams> {
  const LogSessionCompletion(this._repo);
  final MeditationRepository _repo;

  @override
  Future<Result<void>> call(LogSessionCompletionParams params) =>
      _repo.logSessionCompletion(
        sessionId: params.sessionId,
        minutes: params.minutes,
      );
}

final class GetTodayMindfulMinutes implements UseCase<int, NoParams> {
  const GetTodayMindfulMinutes(this._repo);
  final MeditationRepository _repo;

  @override
  Future<Result<int>> call(NoParams params) => _repo.getTodayMindfulMinutes();
}
