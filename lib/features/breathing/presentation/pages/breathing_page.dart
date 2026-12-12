import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/breathing/domain/entities/breathing_pattern.dart';
import 'package:mindful_mile/features/breathing/presentation/bloc/breathing_cubit.dart';
import 'package:mindful_mile/features/breathing/presentation/widgets/harmonic_breathing_canvas.dart';

final class BreathingPage extends StatelessWidget {
  const BreathingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BreathingCubit>(),
      child: const _BreathingView(),
    );
  }
}

final class _BreathingView extends StatefulWidget {
  const _BreathingView();

  @override
  State<_BreathingView> createState() => _BreathingViewState();
}

final class _BreathingViewState extends State<_BreathingView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _elapsedSec = 0;
  Duration _lastTick = Duration.zero;
  int _lastPhaseIdx = -1;
  double _pulseProgress = 1.0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = (_lastTick == Duration.zero)
        ? 0.0
        : (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;

    final cubit = context.read<BreathingCubit>();
    if (!cubit.state.isRunning) return;

    setState(() {
      _elapsedSec += dt;
      if (_pulseProgress < 1.0) {
        _pulseProgress = (_pulseProgress + dt * 1.1).clamp(0.0, 1.0);
      }
      final frame = cubit.state.pattern.evaluate(_elapsedSec);
      if (frame.phaseIndex != _lastPhaseIdx) {
        if (_lastPhaseIdx != -1) {
          HapticFeedback.lightImpact();
          if (frame.phaseIndex == 0) {
            cubit.recordCycle();
          }
        }
        _lastPhaseIdx = frame.phaseIndex;
        _pulseProgress = 0.0;
      }
    });
  }

  void _resetClock() {
    setState(() {
      _elapsedSec = 0;
      _lastPhaseIdx = -1;
      _pulseProgress = 0.0;
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final canvasSize = (constraints.maxHeight * 0.44).clamp(
              200.0,
              272.0,
            );
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.lg,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.lg * 2,
                ),
                child: BlocBuilder<BreathingCubit, BreathingState>(
                  builder: (context, state) {
                    final frame = state.pattern.evaluate(_elapsedSec);
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StaggeredEntrance(
                          child: Column(
                            children: [
                              Text(
                                l10n.pacedBreathEyebrow,
                                style: text.labelSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                state.pattern.subtitle,
                                style: text.headlineMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                alignment: WrapAlignment.center,
                                children: BreathingPattern.presets.map((
                                  preset,
                                ) {
                                  final active =
                                      preset.type == state.pattern.type;
                                  return OutlinedButton(
                                    onPressed: () {
                                      _resetClock();
                                      context
                                          .read<BreathingCubit>()
                                          .selectPattern(preset);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: active
                                          ? p.ink
                                          : Colors.transparent,
                                      foregroundColor: active ? p.bg : p.ink2,
                                      side: BorderSide(
                                        color: active ? p.ink : p.line,
                                      ),
                                      shape: const StadiumBorder(),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                    ),
                                    child: Text(
                                      preset.shortName,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 70),
                          child: Column(
                            children: [
                              SizedBox(
                                width: canvasSize,
                                height: canvasSize,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    CustomPaint(
                                      size: Size.square(canvasSize),
                                      painter: HarmonicBreathingPainter(
                                        scale: frame.scale,
                                        cycleProgress: frame.cycleProgress,
                                        elapsedSeconds: _elapsedSec,
                                        pulseProgress: _pulseProgress,
                                        palette: p,
                                      ),
                                    ),
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          frame.phase.label.toUpperCase(),
                                          style: text.labelSmall?.copyWith(
                                            color: p.ink2,
                                            letterSpacing: 2.2,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${frame.secondsRemaining}',
                                          style: text.displayLarge?.copyWith(
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                frame.phase.hint,
                                style: text.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        StaggeredEntrance(
                          delay: const Duration(milliseconds: 120),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton(
                                onPressed: () {
                                  _resetClock();
                                  context.read<BreathingCubit>().reset();
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: p.ink2,
                                  side: BorderSide(color: p.line),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xl,
                                    vertical: AppSpacing.md + 2,
                                  ),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(l10n.breathReset),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              FilledButton(
                                onPressed: () => context
                                    .read<BreathingCubit>()
                                    .toggleRunning(),
                                style: FilledButton.styleFrom(
                                  backgroundColor: p.accent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xxl,
                                    vertical: AppSpacing.md + 2,
                                  ),
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(
                                  state.isRunning
                                      ? l10n.breathPause
                                      : l10n.breathResume,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
