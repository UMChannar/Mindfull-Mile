import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/async_state_views.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/presentation/bloc/ambient_mixer_cubit.dart';
import 'package:mindful_mile/features/meditation/presentation/bloc/player_bloc.dart';

final class PlayerPage extends StatelessWidget {
  const PlayerPage({
    required this.sessionId,
    this.heroPrefix = 'session',
    this.previewSession,
    super.key,
  });

  final String sessionId;
  final String heroPrefix;
  final MeditationSession? previewSession;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<PlayerBloc>()..add(PlayerSessionStarted(sessionId)),
        ),
        BlocProvider(create: (_) => sl<AmbientMixerCubit>()),
      ],
      child: _PlayerView(
        sessionId: sessionId,
        heroPrefix: heroPrefix,
        previewSession: previewSession,
      ),
    );
  }
}

final class _PlayerView extends StatefulWidget {
  const _PlayerView({
    required this.sessionId,
    required this.heroPrefix,
    required this.previewSession,
  });

  final String sessionId;
  final String heroPrefix;
  final MeditationSession? previewSession;

  @override
  State<_PlayerView> createState() => _PlayerViewState();
}

final class _PlayerViewState extends State<_PlayerView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _discController;

  @override
  void initState() {
    super.initState();
    _discController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _discController.dispose();
    super.dispose();
  }

  String _fmt(int sec) {
    final m = sec ~/ 60;
    final r = sec % 60;
    return '$m:${r.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return BlocListener<PlayerBloc, PlayerState>(
      listenWhen: (prev, curr) => prev.isPlaying != curr.isPlaying,
      listener: (context, state) {
        if (state.isPlaying) {
          _discController.repeat();
        } else {
          _discController.stop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<PlayerBloc, PlayerState>(
            builder: (context, state) {
              final session = state.session ?? widget.previewSession;
              if (state.status == PlayerStatus.failure && session == null) {
                return ErrorView(
                  message: state.failure?.message ?? 'Could not load session.',
                  onRetry: () => context.read<PlayerBloc>().add(
                    PlayerSessionStarted(widget.sessionId),
                  ),
                );
              }
              if (session == null) {
                return const LoadingView();
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.md,
                      AppSpacing.xl,
                      AppSpacing.xl,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - AppSpacing.xl * 1.5,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Top Header with circled hairline close button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              EditorialCircleButton(
                                icon: Icons.keyboard_arrow_down_rounded,
                                tooltip: 'Close player',
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              Text(
                                session.category.toUpperCase(),
                                style: text.labelSmall,
                              ),
                              const SizedBox(width: 44),
                            ],
                          ),

                          // Hero Destination: Acoustic Disc + Title + Narrator
                          Hero(
                            tag: '${widget.heroPrefix}-${session.id}',
                            flightShuttleBuilder: editorialHeroFlightShuttle,
                            child: Material(
                              color: Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.lg,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 184,
                                      height: 184,
                                      child: AnimatedBuilder(
                                        animation: _discController,
                                        builder: (_, _) => CustomPaint(
                                          painter: _AcousticDiscPainter(
                                            angle:
                                                _discController.value *
                                                math.pi *
                                                2,
                                            palette: p,
                                            isPlaying: state.isPlaying,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                    Text(
                                      session.title,
                                      style: text.headlineLarge,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      session.narrator,
                                      style: text.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Scrubber + Transport + 2x2 Ambient Mix Grid
                          StaggeredEntrance(
                            delay: const Duration(milliseconds: 140),
                            child: Column(
                              children: [
                                SliderTheme(
                                  data: SliderTheme.of(context).copyWith(
                                    trackHeight: 2,
                                    overlayShape: const RoundSliderOverlayShape(
                                      overlayRadius: 14,
                                    ),
                                    thumbShape: const RoundSliderThumbShape(
                                      enabledThumbRadius: 6,
                                    ),
                                    activeTrackColor: p.accent,
                                    inactiveTrackColor: p.surface3,
                                    thumbColor: p.accent,
                                  ),
                                  child: Slider(
                                    value: state.elapsedSec
                                        .clamp(0, session.durationSec)
                                        .toDouble(),
                                    max: session.durationSec.toDouble(),
                                    onChanged: (v) => context
                                        .read<PlayerBloc>()
                                        .add(PlayerSeekRequested(v.round())),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        _fmt(state.elapsedSec),
                                        style: text.bodySmall?.copyWith(
                                          color: p.ink3,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        _fmt(session.durationSec),
                                        style: text.bodySmall?.copyWith(
                                          color: p.ink3,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    TextButton(
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        context.read<PlayerBloc>().add(
                                          const PlayerSkipBySeconds(-15),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: p.ink2,
                                      ),
                                      child: const Text('-15s'),
                                    ),
                                    const SizedBox(width: AppSpacing.xl),
                                    InkWell(
                                      onTap: () {
                                        HapticFeedback.lightImpact();
                                        context.read<PlayerBloc>().add(
                                          const PlayerPlayPauseToggled(),
                                        );
                                      },
                                      customBorder: const CircleBorder(),
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        width: 58,
                                        height: 58,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: p.ink,
                                        ),
                                        child: Icon(
                                          state.isPlaying
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          color: p.bg,
                                          size: 26,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xl),
                                    TextButton(
                                      onPressed: () {
                                        HapticFeedback.selectionClick();
                                        context.read<PlayerBloc>().add(
                                          const PlayerSkipBySeconds(15),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        foregroundColor: p.ink2,
                                      ),
                                      child: const Text('+15s'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xl),
                                _AmbientMixGrid(
                                  label: l10n.ambientMixLabel,
                                  palette: p,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _AmbientMixGrid extends StatelessWidget {
  const _AmbientMixGrid({required this.label, required this.palette});
  final String label;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelSmall),
          const SizedBox(height: AppSpacing.md),
          BlocBuilder<AmbientMixerCubit, List<AmbientChannel>>(
            builder: (context, channels) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _AmbientChannelTile(
                          channel: channels[0],
                          palette: palette,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: _AmbientChannelTile(
                          channel: channels[1],
                          palette: palette,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _AmbientChannelTile(
                          channel: channels[2],
                          palette: palette,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: _AmbientChannelTile(
                          channel: channels[3],
                          palette: palette,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

final class _AmbientChannelTile extends StatelessWidget {
  const _AmbientChannelTile({required this.channel, required this.palette});

  final AmbientChannel channel;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              channel.label,
              style: text.bodySmall?.copyWith(color: palette.ink, fontSize: 12),
            ),
            Text(
              '${(channel.volume * 100).round()}%',
              style: text.bodySmall?.copyWith(
                color: palette.ink3,
                fontSize: 11,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            activeTrackColor: palette.accent,
            inactiveTrackColor: palette.surface3,
            thumbColor: palette.accent,
          ),
          child: Slider(
            value: channel.volume,
            onChanged: (v) =>
                context.read<AmbientMixerCubit>().setVolume(channel.id, v),
          ),
        ),
      ],
    );
  }
}

final class _AcousticDiscPainter extends CustomPainter {
  const _AcousticDiscPainter({
    required this.angle,
    required this.palette,
    required this.isPlaying,
  });

  final double angle;
  final EditorialPalette palette;
  final bool isPlaying;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.46;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);

    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = palette.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Dashed second ring matching v3 architectural disc
    final dashPaint = Paint()
      ..color = palette.ink3.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    const dashes = 44;
    const step = (math.pi * 2) / dashes;
    for (var i = 0; i < dashes; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r * 0.78),
        i * step,
        step * 0.45,
        false,
        dashPaint,
      );
    }

    canvas.drawCircle(
      Offset.zero,
      r * 0.58,
      Paint()
        ..color = palette.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    canvas.drawCircle(
      Offset.zero,
      r * 0.38,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Orbiting terracotta dot
    canvas.drawCircle(
      Offset(0, -r * 0.78),
      3.4,
      Paint()..color = palette.accent,
    );

    canvas.restore();

    // Live 7-bar acoustic hairline equalizer
    const barCount = 7;
    const barWidth = 2.2;
    const gap = 4.4;
    final totalW = barCount * barWidth + (barCount - 1) * gap;
    final startX = c.dx - totalW / 2;
    for (var i = 0; i < barCount; i++) {
      final phase = isPlaying
          ? (0.28 + 0.72 * math.sin(angle * 16 + i * 0.95).abs())
          : 0.25;
      final h = 6 + phase * 20;
      final x = startX + i * (barWidth + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, c.dy), width: barWidth, height: h),
          const Radius.circular(2),
        ),
        Paint()..color = palette.accent,
      );
    }
  }

  @override
  bool shouldRepaint(_AcousticDiscPainter old) =>
      old.angle != angle ||
      old.isPlaying != isPlaying ||
      old.palette != palette;
}
