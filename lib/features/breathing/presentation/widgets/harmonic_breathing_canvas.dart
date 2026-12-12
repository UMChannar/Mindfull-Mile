import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';

/// Endel-inspired architectural concentric harmonic wave sculpture.
final class HarmonicBreathingPainter extends CustomPainter {
  const HarmonicBreathingPainter({
    required this.scale,
    required this.cycleProgress,
    required this.elapsedSeconds,
    required this.pulseProgress,
    required this.palette,
  });

  final double scale;
  final double cycleProgress;
  final double elapsedSeconds;
  final double pulseProgress;
  final EditorialPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.45;

    // 1. Hairline outer reference circle & terracotta progress arc
    canvas.drawCircle(
      center,
      maxR,
      Paint()
        ..color = palette.ink.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: maxR),
      -math.pi / 2,
      cycleProgress * math.pi * 2,
      false,
      Paint()
        ..color = palette.accent.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    // 2. Phase-change architectural ripple
    if (pulseProgress > 0 && pulseProgress < 1) {
      final rippleR = maxR * (0.55 + 0.42 * pulseProgress);
      final alpha = (1.0 - pulseProgress) * 0.5;
      canvas.drawCircle(
        center,
        rippleR,
        Paint()
          ..color = palette.accent.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // 3. Concentric harmonic wave rings (6 fine rings, zero neon glow)
    const ringCount = 6;
    const steps = 84;
    for (var r = 0; r < ringCount; r++) {
      final frac = (r + 1) / ringCount;
      final baseR = (maxR * 0.34 + r * (maxR * 0.092)) * scale;
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final angle = (i / steps) * math.pi * 2;
        final wave =
            math.sin(angle * 4 + elapsedSeconds * (0.9 + r * 0.12)) *
            (2.2 * frac * scale);
        final rad = baseR + wave;
        final pt = Offset(
          center.dx + math.cos(angle) * rad,
          center.dy + math.sin(angle) * rad,
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();

      final isOuter = r == ringCount - 1;
      canvas.drawPath(
        path,
        Paint()
          ..color = isOuter
              ? palette.accent.withValues(alpha: 0.72)
              : palette.ink.withValues(alpha: 0.07 + frac * 0.14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isOuter ? 1.8 : 1.1,
      );
    }

    // 4. Inner matte disc
    final discR = maxR * 0.32 * (0.88 + scale * 0.16);
    canvas.drawCircle(
      center,
      discR,
      Paint()..color = palette.surface.withValues(alpha: 0.92),
    );
    canvas.drawCircle(
      center,
      discR,
      Paint()
        ..color = palette.accent.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(HarmonicBreathingPainter old) =>
      old.scale != scale ||
      old.cycleProgress != cycleProgress ||
      old.elapsedSeconds != elapsedSeconds ||
      old.pulseProgress != pulseProgress ||
      old.palette != palette;
}
