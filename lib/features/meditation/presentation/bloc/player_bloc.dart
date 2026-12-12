import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/error/failures.dart';
import 'package:mindful_mile/core/error/result.dart';
import 'package:mindful_mile/core/services/audio_player_service.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/domain/usecases/meditation_usecases.dart';

sealed class PlayerEvent extends Equatable {
  const PlayerEvent();
  @override
  List<Object?> get props => const [];
}

final class PlayerSessionStarted extends PlayerEvent {
  const PlayerSessionStarted(this.sessionId);
  final String sessionId;
  @override
  List<Object?> get props => [sessionId];
}

final class PlayerPlayPauseToggled extends PlayerEvent {
  const PlayerPlayPauseToggled();
}

final class PlayerSeekRequested extends PlayerEvent {
  const PlayerSeekRequested(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

final class PlayerSkipBySeconds extends PlayerEvent {
  const PlayerSkipBySeconds(this.deltaSeconds);
  final int deltaSeconds;
  @override
  List<Object?> get props => [deltaSeconds];
}

final class _PlayerTicked extends PlayerEvent {
  const _PlayerTicked();
}

enum PlayerStatus { initial, loading, ready, failure }

final class PlayerState extends Equatable {
  const PlayerState({
    this.status = PlayerStatus.initial,
    this.session,
    this.isPlaying = false,
    this.elapsedSec = 0,
    this.loggedCompletion = false,
    this.failure,
  });

  final PlayerStatus status;
  final MeditationSession? session;
  final bool isPlaying;
  final int elapsedSec;
  final bool loggedCompletion;
  final Failure? failure;

  PlayerState copyWith({
    PlayerStatus? status,
    MeditationSession? session,
    bool? isPlaying,
    int? elapsedSec,
    bool? loggedCompletion,
    Failure? failure,
  }) {
    return PlayerState(
      status: status ?? this.status,
      session: session ?? this.session,
      isPlaying: isPlaying ?? this.isPlaying,
      elapsedSec: elapsedSec ?? this.elapsedSec,
      loggedCompletion: loggedCompletion ?? this.loggedCompletion,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    isPlaying,
    elapsedSec,
    loggedCompletion,
    failure,
  ];
}

final class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc({
    required this.getSessionById,
    required this.logCompletion,
    required this.audioService,
  }) : super(const PlayerState()) {
    on<PlayerSessionStarted>(_onStarted, transformer: restartable());
    on<PlayerPlayPauseToggled>(_onTogglePlay);
    on<PlayerSeekRequested>(_onSeek);
    on<PlayerSkipBySeconds>(_onSkip);
    on<_PlayerTicked>(_onTicked);
  }

  final GetSessionById getSessionById;
  final LogSessionCompletion logCompletion;
  final AudioPlayerService audioService;
  Timer? _timer;

  Future<void> _onStarted(
    PlayerSessionStarted event,
    Emitter<PlayerState> emit,
  ) async {
    emit(state.copyWith(status: PlayerStatus.loading));
    final res = await getSessionById(event.sessionId);
    switch (res) {
      case Ok(:final value):
        await audioService.loadAsset(value.audioAsset);
        await audioService.play();
        _startTimer();
        emit(
          state.copyWith(
            status: PlayerStatus.ready,
            session: value,
            isPlaying: true,
            elapsedSec: 0,
            loggedCompletion: false,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: PlayerStatus.failure, failure: failure));
    }
  }

  Future<void> _onTogglePlay(
    PlayerPlayPauseToggled event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.isPlaying) {
      await audioService.pause();
      emit(state.copyWith(isPlaying: false));
    } else {
      await audioService.play();
      emit(state.copyWith(isPlaying: true));
    }
  }

  void _onSeek(PlayerSeekRequested event, Emitter<PlayerState> emit) {
    final maxSec = state.session?.durationSec ?? 0;
    emit(state.copyWith(elapsedSec: event.seconds.clamp(0, maxSec)));
  }

  void _onSkip(PlayerSkipBySeconds event, Emitter<PlayerState> emit) {
    final maxSec = state.session?.durationSec ?? 0;
    emit(
      state.copyWith(
        elapsedSec: (state.elapsedSec + event.deltaSeconds).clamp(0, maxSec),
      ),
    );
  }

  Future<void> _onTicked(_PlayerTicked event, Emitter<PlayerState> emit) async {
    final session = state.session;
    if (!state.isPlaying || session == null) return;
    final next = (state.elapsedSec + 1).clamp(0, session.durationSec);
    var logged = state.loggedCompletion;
    if (!logged && next >= (session.durationSec * 0.8).round()) {
      logged = true;
      await logCompletion(
        LogSessionCompletionParams(
          sessionId: session.id,
          minutes: session.durationMinutes,
        ),
      );
    }
    if (next >= session.durationSec) {
      await audioService.pause();
      emit(
        state.copyWith(
          elapsedSec: next,
          isPlaying: false,
          loggedCompletion: logged,
        ),
      );
    } else {
      emit(state.copyWith(elapsedSec: next, loggedCompletion: logged));
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isClosed) add(const _PlayerTicked());
    });
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await audioService.stop();
    await audioService.stopAllAmbient();
    return super.close();
  }
}
