import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bespoke thin-stroke editorial mood glyph (1 = Heavy .. 5 = Bright).
final class MoodGlyph extends StatelessWidget {
  const MoodGlyph({
    required this.score,
    required this.color,
    this.size = 20,
    super.key,
  });

  final int score;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MoodGlyphPainter(score: score, color: color),
    );
  }
}

final class _MoodGlyphPainter extends CustomPainter {
  const _MoodGlyphPainter({required this.score, required this.color});

  final int score;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final center = Offset(s / 2, s / 2);
    canvas.drawCircle(center, s * 0.42, paint);

    // Eyes
    final eyeY = s * 0.42;
    if (score == 5) {
      final leftArc = Path()
        ..moveTo(s * 0.31, eyeY)
        ..quadraticBezierTo(s * 0.36, eyeY - s * 0.06, s * 0.41, eyeY);
      final rightArc = Path()
        ..moveTo(s * 0.59, eyeY)
        ..quadraticBezierTo(s * 0.64, eyeY - s * 0.06, s * 0.69, eyeY);
      canvas.drawPath(leftArc, paint);
      canvas.drawPath(rightArc, paint);
    } else {
      final dot = Paint()..color = color;
      canvas.drawCircle(Offset(s * 0.37, eyeY), s * 0.04, dot);
      canvas.drawCircle(Offset(s * 0.63, eyeY), s * 0.04, dot);
    }

    // Mouth
    final mouth = Path();
    switch (score) {
      case 1:
        mouth
          ..moveTo(s * 0.34, s * 0.68)
          ..quadraticBezierTo(s * 0.5, s * 0.56, s * 0.66, s * 0.68);
      case 2:
        mouth
          ..moveTo(s * 0.36, s * 0.65)
          ..quadraticBezierTo(s * 0.5, s * 0.60, s * 0.64, s * 0.65);
      case 3:
        mouth
          ..moveTo(s * 0.36, s * 0.63)
          ..lineTo(s * 0.64, s * 0.63);
      case 4:
        mouth
          ..moveTo(s * 0.36, s * 0.60)
          ..quadraticBezierTo(s * 0.5, s * 0.69, s * 0.64, s * 0.60);
      default:
        mouth
          ..moveTo(s * 0.33, s * 0.58)
          ..quadraticBezierTo(s * 0.5, s * 0.74, s * 0.67, s * 0.58);
    }
    canvas.drawPath(mouth, paint);
  }

  @override
  bool shouldRepaint(_MoodGlyphPainter old) =>
      old.score != score || old.color != color;
}

/// Architectural concentric rings artwork for onboarding & audio cards.
final class ConcentricMark extends StatelessWidget {
  const ConcentricMark({
    required this.lineColor,
    required this.accentColor,
    this.size = 112,
    this.rings = 4,
    super.key,
  });

  final Color lineColor;
  final Color accentColor;
  final double size;
  final int rings;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ConcentricMarkPainter(
        lineColor: lineColor,
        accentColor: accentColor,
        rings: rings,
      ),
    );
  }
}

final class _ConcentricMarkPainter extends CustomPainter {
  const _ConcentricMarkPainter({
    required this.lineColor,
    required this.accentColor,
    required this.rings,
  });

  final Color lineColor;
  final Color accentColor;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.46;

    for (var i = 0; i < rings; i++) {
      final frac = (i + 1) / rings;
      final r = maxR * frac;
      final isInnerAccent = i == 0;
      final paint = Paint()
        ..color = isInnerAccent ? accentColor : lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isInnerAccent ? 1.4 : 1.0;

      if (i.isOdd) {
        _drawDashedCircle(canvas, c, r, paint);
      } else {
        canvas.drawCircle(c, r, paint);
      }
    }

    canvas.drawCircle(c, 4.5, Paint()..color = accentColor);
  }

  void _drawDashedCircle(Canvas canvas, Offset c, double r, Paint paint) {
    const dashes = 28;
    const step = (math.pi * 2) / dashes;
    for (var i = 0; i < dashes; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        i * step,
        step * 0.7,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ConcentricMarkPainter old) =>
      old.lineColor != lineColor ||
      old.accentColor != accentColor ||
      old.rings != rings;
}

IconData habitIconFromKey(String key) {
  return switch (key) {
    'moon' => Icons.bedtime_outlined,
    'drop' => Icons.water_drop_outlined,
    'walk' => Icons.directions_walk_outlined,
    'book' => Icons.menu_book_outlined,
    'pen' => Icons.edit_outlined,
    'sun' => Icons.wb_sunny_outlined,
    _ => Icons.circle_outlined,
  };
}
