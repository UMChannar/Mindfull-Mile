import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/clock.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/async_state_views.dart';
import 'package:mindful_mile/core/widgets/editorial_icons.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/mood/presentation/bloc/mood_bloc.dart';
import 'package:table_calendar/table_calendar.dart';

final class MoodPage extends StatelessWidget {
  const MoodPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MoodBloc>()..add(const MoodSubscriptionRequested()),
      child: const _MoodView(),
    );
  }
}

final class _MoodView extends StatelessWidget {
  const _MoodView();

  static const _moodLabels = ['Heavy', 'Low', 'Even', 'Clear', 'Bright'];
  static const _tags = [
    'Sleep',
    'Walk',
    'Work',
    'Family',
    'Reading',
    'Solitude',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return BlocListener<MoodBloc, MoodState>(
      listenWhen: (prev, curr) => curr.justSaved,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.moodSavedToast)));
      },
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<MoodBloc, MoodState>(
            builder: (context, state) {
              if (state.status == MoodStatus.initial ||
                  state.status == MoodStatus.loading) {
                return const LoadingView();
              }
              if (state.status == MoodStatus.failure) {
                return ErrorView(
                  message:
                      state.failure?.message ?? 'Could not load mood data.',
                  onRetry: () => context.read<MoodBloc>().add(
                    const MoodSubscriptionRequested(),
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StaggeredEntrance(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.reflectionEyebrow, style: text.labelSmall),
                          const SizedBox(height: 2),
                          Text(
                            l10n.moodAndPatternsTitle,
                            style: text.headlineLarge,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 50),
                      child: _MoodLoggerCard(
                        selectedScore: state.selectedScore,
                        selectedTags: state.selectedTags,
                        moodLabels: _moodLabels,
                        tags: _tags,
                        palette: p,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 100),
                      child: _MoodTrendCard(state: state, palette: p),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 150),
                      child: _MoodCalendarCard(state: state, palette: p),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

final class _MoodLoggerCard extends StatelessWidget {
  const _MoodLoggerCard({
    required this.selectedScore,
    required this.selectedTags,
    required this.moodLabels,
    required this.tags,
    required this.palette,
  });

  final int selectedScore;
  final Set<String> selectedTags;
  final List<String> moodLabels;
  final List<String> tags;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MoodBloc>();
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: List.generate(5, (i) {
              final score = i + 1;
              final active = selectedScore == score;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: i < 4 ? 6 : 0),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      bloc.add(MoodScoreSelected(score));
                    },
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: AnimatedScale(
                      scale: active ? 1.03 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 2,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? palette.accentSoft
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: active ? palette.accent : palette.line,
                          ),
                        ),
                        child: Column(
                          children: [
                            MoodGlyph(
                              score: score,
                              color: active ? palette.accent : palette.ink2,
                            ),
                            const SizedBox(height: 5),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                moodLabels[i],
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: active ? palette.accent : palette.ink2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags.map((tag) {
              final active = selectedTags.contains(tag);
              return InkWell(
                onTap: () => bloc.add(MoodTagToggled(tag)),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: active ? palette.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: active ? palette.ink : palette.line,
                    ),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: active ? palette.bg : palette.ink2,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              bloc.add(const MoodEntrySubmitted());
            },
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
              shape: const StadiumBorder(),
            ),
            child: Text(context.l10n.saveEntryButton),
          ),
        ],
      ),
    );
  }
}

final class _MoodTrendCard extends StatelessWidget {
  const _MoodTrendCard({required this.state, required this.palette});
  final MoodState state;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final now = DateTime.now();
    final values = <double>[];

    for (var i = state.rangeDays - 1; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final val = state.insights.dailyAverageByDate[localDateKey(day)];
      if (val != null) {
        values.add(val);
      }
    }

    final lift = state.insights.meditationLiftPercent;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.trajectoryLabel, style: text.labelSmall),
              Row(
                children: [
                  _RangePill(
                    label: '7D',
                    active: state.rangeDays == 7,
                    palette: palette,
                    onTap: () =>
                        context.read<MoodBloc>().add(const MoodRangeChanged(7)),
                  ),
                  const SizedBox(width: 4),
                  _RangePill(
                    label: '30D',
                    active: state.rangeDays == 30,
                    palette: palette,
                    onTap: () => context.read<MoodBloc>().add(
                      const MoodRangeChanged(30),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 100,
            child: values.length < 2
                ? Center(
                    child: Text(l10n.emptyMoodSubtitle, style: text.bodySmall),
                  )
                : _AnimatedBezierCurve(
                    key: ValueKey(
                      '${state.rangeDays}-${values.length}-${values.last}',
                    ),
                    values: values,
                    palette: palette,
                  ),
          ),
          if (lift != null && lift > 0) ...[
            Divider(height: AppSpacing.xl, color: palette.line),
            RichText(
              text: TextSpan(
                style: text.bodySmall,
                children: [
                  const TextSpan(text: 'Mood averages '),
                  TextSpan(
                    text: '+$lift% higher',
                    style: TextStyle(
                      color: palette.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(text: ' on days you meditate or breathe.'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Self-drawing editorial terracotta Bézier curve matching v3 `curve-draw`.
final class _AnimatedBezierCurve extends StatefulWidget {
  const _AnimatedBezierCurve({
    required this.values,
    required this.palette,
    super.key,
  });

  final List<double> values;
  final EditorialPalette palette;

  @override
  State<_AnimatedBezierCurve> createState() => _AnimatedBezierCurveState();
}

final class _AnimatedBezierCurveState extends State<_AnimatedBezierCurve>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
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
      builder: (_, _) => CustomPaint(
        size: Size.infinite,
        painter: _BezierCurvePainter(
          values: widget.values,
          progress: Curves.easeOutCubic.transform(_controller.value),
          palette: widget.palette,
        ),
      ),
    );
  }
}

final class _BezierCurvePainter extends CustomPainter {
  const _BezierCurvePainter({
    required this.values,
    required this.progress,
    required this.palette,
  });

  final List<double> values;
  final double progress;
  final EditorialPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 10.0;
    const padY = 12.0;
    final usableW = size.width - padX * 2;
    final usableH = size.height - padY * 2;

    // Subtle dashed horizontal midpoint reference line
    final midY = size.height / 2;
    final dashPaint = Paint()
      ..color = palette.line
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, midY), Offset(x + 3, midY), dashPaint);
    }

    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = padX + (i / (values.length - 1)) * usableW;
      final norm = ((values[i] - 1.0) / 4.0).clamp(0.0, 1.0);
      final y = size.height - padY - norm * usableH;
      pts.add(Offset(x, y));
    }

    final fullPath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final curr = pts[i];
      final cx = (prev.dx + curr.dx) / 2;
      fullPath.cubicTo(cx, prev.dy, cx, curr.dy, curr.dx, curr.dy);
    }

    // Draw path progressively from 0 -> progress using PathMetrics
    final metrics = fullPath.computeMetrics().toList();
    final drawnPath = Path();
    for (final ui.PathMetric metric in metrics) {
      drawnPath.addPath(
        metric.extractPath(0, metric.length * progress),
        Offset.zero,
      );
    }

    canvas.drawPath(
      drawnPath,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // Reveal points as the drawn curve passes them
    for (var i = 0; i < pts.length; i++) {
      final threshold = i / (pts.length - 1);
      if (progress + 0.02 < threshold) continue;
      final pt = pts[i];
      canvas.drawCircle(pt, 3.6, Paint()..color = palette.surface);
      canvas.drawCircle(
        pt,
        3.6,
        Paint()
          ..color = palette.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9,
      );
    }
  }

  @override
  bool shouldRepaint(_BezierCurvePainter old) =>
      old.progress != progress ||
      old.values != values ||
      old.palette != palette;
}

final class _RangePill extends StatelessWidget {
  const _RangePill({
    required this.label,
    required this.active,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool active;
  final EditorialPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: active ? palette.surface2 : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: active ? palette.ink : palette.ink3,
          ),
        ),
      ),
    );
  }
}

final class _MoodCalendarCard extends StatelessWidget {
  const _MoodCalendarCard({required this.state, required this.palette});
  final MoodState state;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final avg = state.insights.averageScore;
    final text = Theme.of(context).textTheme;
    final monthTitle = DateFormat('MMMM').format(now).toUpperCase();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: palette.line),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(monthTitle, style: text.labelSmall),
              if (avg > 0)
                Text(
                  'Avg ${avg.toStringAsFixed(1)}',
                  style: text.bodySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TableCalendar<void>(
            firstDay: DateTime(now.year - 1, 1, 1),
            lastDay: DateTime(now.year + 1, 12, 31),
            focusedDay: now,
            startingDayOfWeek: StartingDayOfWeek.monday,
            headerVisible: false,
            rowHeight: 40,
            daysOfWeekHeight: 22,
            availableGestures: AvailableGestures.none,
            daysOfWeekStyle: DaysOfWeekStyle(
              dowTextFormatter: (date, locale) =>
                  DateFormat.E(locale).format(date).substring(0, 1),
              weekdayStyle: TextStyle(fontSize: 10.5, color: palette.ink3),
              weekendStyle: TextStyle(fontSize: 10.5, color: palette.ink3),
            ),
            calendarBuilders: CalendarBuilders(
              defaultBuilder: (context, day, focusedDay) =>
                  _dayCell(day, palette),
              todayBuilder: (context, day, focusedDay) =>
                  _dayCell(day, palette, isToday: true),
              outsideBuilder: (context, day, focusedDay) =>
                  const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayCell(
    DateTime day,
    EditorialPalette palette, {
    bool isToday = false,
  }) {
    final score = state.insights.dailyAverageByDate[localDateKey(day)];
    final alpha = score == null
        ? 0.0
        : (0.20 + ((score - 1) / 4) * 0.80).clamp(0.20, 1.0);
    return Container(
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: score != null
            ? palette.accent.withValues(alpha: alpha)
            : palette.surface2,
        borderRadius: BorderRadius.circular(8),
        border: isToday ? Border.all(color: palette.ink, width: 1.1) : null,
      ),
      alignment: Alignment.center,
      child: Text(
        '${day.day}',
        style: TextStyle(
          fontSize: 11,
          color: (score ?? 0) >= 3.8 ? Colors.white : palette.ink2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
