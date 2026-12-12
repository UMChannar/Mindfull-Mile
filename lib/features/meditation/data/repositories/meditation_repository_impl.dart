import 'package:mindful_mile/core/error/exceptions.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/features/meditation/data/datasources/meditation_local_data_source.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/domain/repositories/meditation_repository.dart';
import 'package:uuid/uuid.dart';

final class MeditationRepositoryImpl implements MeditationRepository {
  MeditationRepositoryImpl(this._local, this._clock);

  final MeditationLocalDataSource _local;
  final Clock _clock;
  static const Uuid _uuid = Uuid();

  @override
  Future<Result<List<MeditationSession>>> getSessions() =>
      guard(_local.getSessions);

  @override
  Future<Result<MeditationSession>> getSessionById(String sessionId) {
    return guard(() async {
      final s = await _local.getSessionById(sessionId);
      if (s == null) {
        throw const CacheException('Session not found.');
      }
      return s;
    });
  }

  @override
  Future<Result<void>> logSessionCompletion({
    required String sessionId,
    required int minutes,
  }) {
    return guard(() async {
      final now = _clock.now();
      await _local.insertSessionLog(
        id: _uuid.v4(),
        sessionId: sessionId,
        dateKey: localDateKey(now),
        minutes: minutes,
        nowMs: now.toUtc().millisecondsSinceEpoch,
      );
    });
  }

  @override
  Future<Result<int>> getTodayMindfulMinutes() =>
      guard(() => _local.getMinutesForDate(localDateKey(_clock.now())));
}
