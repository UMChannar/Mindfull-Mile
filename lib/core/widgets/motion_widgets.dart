import 'package:flutter/material.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';

/// Restrained architectural entrance animation (fade + gentle upward rise).
final class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
    this.offsetY = 12,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

final class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curve);

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(offset: _slide.value, child: child),
      ),
      child: widget.child,
    );
  }
}

/// Zero-overflow shared-element Hero flight shuttle that cleanly morphs the
/// editorial surface container and crossfades between source & destination.
Widget editorialHeroFlightShuttle(
  BuildContext flightContext,
  Animation<double> animation,
  HeroFlightDirection flightDirection,
  BuildContext fromHeroContext,
  BuildContext toHeroContext,
) {
  final p = flightContext.palette;
  final curved = CurvedAnimation(
    parent: animation,
    curve: Curves.easeInOutCubicEmphasized,
  );
  final fromHero = fromHeroContext.widget as Hero;
  final toHero = toHeroContext.widget as Hero;

  return AnimatedBuilder(
    animation: curved,
    builder: (context, _) {
      final t = curved.value;
      final radius = BorderRadius.circular(22 * (1 - t * 0.2));
      return Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: radius,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color.lerp(p.surface, p.bg, t),
              borderRadius: radius,
              border: Border.all(
                color: p.line.withValues(alpha: (1 - t * 0.6).clamp(0.0, 1.0)),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (t < 0.65)
                      Opacity(
                        opacity: (1 - t / 0.65).clamp(0.0, 1.0),
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: fromHero.child,
                          ),
                        ),
                      ),
                    if (t > 0.25)
                      Opacity(
                        opacity: ((t - 0.25) / 0.75).clamp(0.0, 1.0),
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: SizedBox(
                            width: constraints.maxWidth,
                            child: toHero.child,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}

/// Editorial circled hairline icon button matching v3 design.
final class EditorialCircleButton extends StatelessWidget {
  const EditorialCircleButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final button = InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.line),
            ),
            child: Icon(icon, size: 18, color: p.ink),
          ),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

/// Bespoke thin-stroke horizon mood nav icon matching v3 design.
final class MoodNavIcon extends StatelessWidget {
  const MoodNavIcon({required this.color, this.size = 20, super.key});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _MoodNavIconPainter(color),
    );
  }
}

final class _MoodNavIconPainter extends CustomPainter {
  const _MoodNavIconPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final arc = Path()
      ..moveTo(w * 0.12, w * 0.68)
      ..quadraticBezierTo(w * 0.5, w * 0.28, w * 0.88, w * 0.68);
    canvas.drawPath(arc, paint);
    canvas.drawCircle(Offset(w * 0.5, w * 0.30), w * 0.10, paint);
  }

  @override
  bool shouldRepaint(_MoodNavIconPainter old) => old.color != color;
}
