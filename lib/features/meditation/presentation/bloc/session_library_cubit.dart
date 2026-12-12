import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/usecase/usecase.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/domain/usecases/meditation_usecases.dart';

enum SessionLibraryStatus { initial, loading, success, empty, failure }

final class SessionLibraryState extends Equatable {
  const SessionLibraryState({
    this.status = SessionLibraryStatus.initial,
    this.sessions = const [],
    this.failure,
  });

  final SessionLibraryStatus status;
  final List<MeditationSession> sessions;
  final Failure? failure;

  SessionLibraryState copyWith({
    SessionLibraryStatus? status,
    List<MeditationSession>? sessions,
    Failure? failure,
  }) {
    return SessionLibraryState(
      status: status ?? this.status,
      sessions: sessions ?? this.sessions,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [status, sessions, failure];
}

final class SessionLibraryCubit extends Cubit<SessionLibraryState> {
  SessionLibraryCubit(this._getSessions) : super(const SessionLibraryState());

  final GetSessions _getSessions;

  Future<void> load() async {
    emit(state.copyWith(status: SessionLibraryStatus.loading));
    final result = await _getSessions(const NoParams());
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: value.isEmpty
                ? SessionLibraryStatus.empty
                : SessionLibraryStatus.success,
            sessions: value,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: SessionLibraryStatus.failure,
            failure: failure,
          ),
        );
    }
  }
}
