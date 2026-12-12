import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';

final class SessionCard extends StatelessWidget {
  const SessionCard({
    required this.session,
    required this.onTap,
    this.heroPrefix = 'session',
    this.emphasized = false,
    super.key,
  });

  final MeditationSession session;
  final VoidCallback onTap;
  final String heroPrefix;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppRadius.xl);

    return Hero(
      tag: '$heroPrefix-${session.id}',
      flightShuttleBuilder: editorialHeroFlightShuttle,
      child: Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Container(
              padding: EdgeInsets.all(emphasized ? 20 : 16),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: radius,
                border: Border.all(color: p.line),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -28,
                    top: -18,
                    bottom: -18,
                    child: IgnorePointer(
                      child: SizedBox(
                        width: 112,
                        child: CustomPaint(
                          painter: _SessionRingsPainter(
                            color: (emphasized ? p.accent : p.ink3).withValues(
                              alpha: 0.28,
                            ),
                            rings: session.rings.clamp(3, 6),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${session.category.toUpperCase()} · ${session.durationMinutes} MIN',
                              style: text.labelSmall?.copyWith(color: p.accent),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              session.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: emphasized
                                  ? text.headlineMedium
                                  : text.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              session.narrator,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Container(
                        width: emphasized ? 44 : 38,
                        height: emphasized ? 44 : 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: emphasized ? p.ink : p.bg,
                          border: Border.all(
                            color: emphasized ? p.ink : p.line,
                          ),
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          size: 20,
                          color: emphasized ? p.bg : p.ink,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _SessionRingsPainter extends CustomPainter {
  const _SessionRingsPainter({required this.color, required this.rings});
  final Color color;
  final int rings;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.62, size.height / 2);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (var i = 0; i < rings; i++) {
      final r = 16.0 + i * 11.5;
      if (i.isOdd) {
        const dashes = 28;
        const step = (math.pi * 2) / dashes;
        for (var d = 0; d < dashes; d += 2) {
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: r),
            d * step,
            step * 0.65,
            false,
            paint,
          );
        }
      } else {
        canvas.drawCircle(center, r, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SessionRingsPainter old) =>
      old.color != color || old.rings != rings;
}
