import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';

abstract interface class MeditationRepository {
  Future<Result<List<MeditationSession>>> getSessions();
  Future<Result<MeditationSession>> getSessionById(String sessionId);
  Future<Result<void>> logSessionCompletion({
    required String sessionId,
    required int minutes,
  });
  Future<Result<int>> getTodayMindfulMinutes();
}
