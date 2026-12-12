import 'dart:math' as math;

import 'package:equatable/equatable.dart';

final class BreathingPhase extends Equatable {
  const BreathingPhase({
    required this.label,
    required this.seconds,
    required this.fromScale,
    required this.toScale,
    required this.hint,
  });

  final String label;
  final int seconds;
  final double fromScale;
  final double toScale;
  final String hint;

  @override
  List<Object?> get props => [label, seconds, fromScale, toScale, hint];
}

final class BreathingFrame extends Equatable {
  const BreathingFrame({
    required this.phaseIndex,
    required this.phase,
    required this.secondsRemaining,
    required this.scale,
    required this.cycleProgress,
  });

  final int phaseIndex;
  final BreathingPhase phase;
  final int secondsRemaining;
  final double scale;
  final double cycleProgress;

  @override
  List<Object?> get props => [
    phaseIndex,
    phase,
    secondsRemaining,
    scale,
    cycleProgress,
  ];
}

enum BreathingPatternType { box, fourSevenEight, coherent }

final class BreathingPattern extends Equatable {
  const BreathingPattern({
    required this.type,
    required this.shortName,
    required this.subtitle,
    required this.phases,
  });

  final BreathingPatternType type;
  final String shortName;
  final String subtitle;
  final List<BreathingPhase> phases;

  int get totalCycleSeconds =>
      phases.fold<int>(0, (sum, phase) => sum + phase.seconds);

  BreathingFrame evaluate(double elapsedSeconds) {
    final total = totalCycleSeconds.toDouble();
    final pos = elapsedSeconds % total;
    var acc = 0.0;
    var phaseIdx = 0;
    var phaseElapsed = 0.0;

    for (var i = 0; i < phases.length; i++) {
      final dur = phases[i].seconds.toDouble();
      if (pos < acc + dur) {
        phaseIdx = i;
        phaseElapsed = pos - acc;
        break;
      }
      acc += dur;
    }

    final phase = phases[phaseIdx];
    final t = (phaseElapsed / phase.seconds).clamp(0.0, 1.0);
    final eased = 0.5 - 0.5 * math.cos(t * math.pi);
    final scale = phase.fromScale + (phase.toScale - phase.fromScale) * eased;
    final remaining = (phase.seconds - phaseElapsed).ceil().clamp(
      1,
      phase.seconds,
    );

    return BreathingFrame(
      phaseIndex: phaseIdx,
      phase: phase,
      secondsRemaining: remaining,
      scale: scale,
      cycleProgress: (pos / total).clamp(0.0, 1.0),
    );
  }

  static const BreathingPattern box = BreathingPattern(
    type: BreathingPatternType.box,
    shortName: 'Box 4·4·4·4',
    subtitle: 'Balanced autonomic reset',
    phases: [
      BreathingPhase(
        label: 'Inhale',
        seconds: 4,
        fromScale: 0.48,
        toScale: 1.0,
        hint: 'Slowly through the nose',
      ),
      BreathingPhase(
        label: 'Hold',
        seconds: 4,
        fromScale: 1.0,
        toScale: 1.0,
        hint: 'Keep shoulders soft',
      ),
      BreathingPhase(
        label: 'Exhale',
        seconds: 4,
        fromScale: 1.0,
        toScale: 0.48,
        hint: 'Steady, unhurried release',
      ),
      BreathingPhase(
        label: 'Hold',
        seconds: 4,
        fromScale: 0.48,
        toScale: 0.48,
        hint: 'Rest in quiet stillness',
      ),
    ],
  );

  static const BreathingPattern fourSevenEight = BreathingPattern(
    type: BreathingPatternType.fourSevenEight,
    shortName: '4·7·8',
    subtitle: 'Downshift before sleep',
    phases: [
      BreathingPhase(
        label: 'Inhale',
        seconds: 4,
        fromScale: 0.46,
        toScale: 1.0,
        hint: 'Quiet inhale',
      ),
      BreathingPhase(
        label: 'Hold',
        seconds: 7,
        fromScale: 1.0,
        toScale: 1.0,
        hint: 'Soften jaw and brow',
      ),
      BreathingPhase(
        label: 'Exhale',
        seconds: 8,
        fromScale: 1.0,
        toScale: 0.46,
        hint: 'Long, complete exhale',
      ),
    ],
  );

  static const BreathingPattern coherent = BreathingPattern(
    type: BreathingPatternType.coherent,
    shortName: 'Coherent 5·5',
    subtitle: 'Resonant heart rhythm',
    phases: [
      BreathingPhase(
        label: 'Inhale',
        seconds: 5,
        fromScale: 0.5,
        toScale: 1.0,
        hint: 'Smooth, continuous breath in',
      ),
      BreathingPhase(
        label: 'Exhale',
        seconds: 5,
        fromScale: 1.0,
        toScale: 0.5,
        hint: 'Smooth, continuous breath out',
      ),
    ],
  );

  static const List<BreathingPattern> presets = [box, fourSevenEight, coherent];

  @override
  List<Object?> get props => [type, shortName, subtitle, phases];
}
