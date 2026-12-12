import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/router/routes.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/theme/theme_cubit.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/async_state_views.dart';
import 'package:mindful_mile/core/widgets/editorial_icons.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/habits/presentation/widgets/habit_row_card.dart';
import 'package:mindful_mile/features/meditation/presentation/widgets/session_card.dart';
import 'package:mindful_mile/features/today/presentation/bloc/today_bloc.dart';

final class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TodayBloc>()..add(const TodaySubscriptionRequested()),
      child: const _TodayView(),
    );
  }
}

final class _TodayView extends StatelessWidget {
  const _TodayView();

  static const _moodLabels = ['Heavy', 'Low', 'Even', 'Clear', 'Bright'];

  String _greeting(BuildContext context, String name) {
    final hour = DateTime.now().hour;
    final l10n = context.l10n;
    if (hour < 12) return l10n.greetingMorning(name);
    if (hour < 17) return l10n.greetingAfternoon(name);
    return l10n.greetingEvening(name);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final dateLabel = DateFormat('EEEE · d MMM')
        .format(DateTime.now())
        .toUpperCase();

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TodayBloc, TodayState>(
          builder: (context, state) {
            if (state.status == TodayStatus.initial ||
                state.status == TodayStatus.loading) {
              return const LoadingView();
            }
            if (state.status == TodayStatus.failure) {
              return ErrorView(
                message: state.failure?.message ?? 'Could not load Today.',
                onRetry: () => context.read<TodayBloc>().add(
                  const TodaySubscriptionRequested(),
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
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(dateLabel, style: text.labelSmall),
                              const SizedBox(height: 4),
                              Text(
                                _greeting(context, state.userName),
                                style: text.headlineLarge,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.switchThemeTooltip,
                              onPressed: () =>
                                  context.read<ThemeCubit>().toggle(),
                              icon: Icon(
                                Theme.of(context).brightness == Brightness.dark
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                size: 19,
                                color: p.ink2,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                border: Border.all(color: p.line),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.local_fire_department_outlined,
                                    size: 15,
                                    color: p.accent,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${state.overallStreak}',
                                    style: text.bodySmall?.copyWith(
                                      color: p.accent,
                                      fontWeight: FontWeight.w600,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  StaggeredEntrance(
                    delay: const Duration(milliseconds: 50),
                    child: _ProgressSummaryCard(state: state, palette: p),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  StaggeredEntrance(
                    delay: const Duration(milliseconds: 95),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l10n.checkInLabel, style: text.labelSmall),
                            Text(
                              state.todayMoodScore != null
                                  ? l10n.checkInRecorded
                                  : l10n.checkInPrompt,
                              style: text.bodySmall?.copyWith(
                                color: state.todayMoodScore != null
                                    ? p.accent
                                    : p.ink3,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm + 2),
                        Row(
                          children: List.generate(5, (i) {
                            final score = i + 1;
                            final active = state.todayMoodScore == score;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: i < 4 ? 7 : 0),
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    context.read<TodayBloc>().add(
                                      TodayQuickMoodLogged(score),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.moodSavedToast),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md + 4,
                                  ),
                                  child: AnimatedScale(
                                    scale: active ? 1.03 : 1.0,
                                    duration: const Duration(milliseconds: 180),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                        horizontal: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? p.accentSoft
                                            : p.surface,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.md + 4,
                                        ),
                                        border: Border.all(
                                          color: active ? p.accent : p.line,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          MoodGlyph(
                                            score: score,
                                            color: active ? p.accent : p.ink2,
                                          ),
                                          const SizedBox(height: 5),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              _moodLabels[i],
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color: active
                                                    ? p.accent
                                                    : p.ink2,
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
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  StaggeredEntrance(
                    delay: const Duration(milliseconds: 130),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(l10n.ritualsLabel, style: text.labelSmall),
                        Text(
                          l10n.tapRowForDetail,
                          style: text.bodySmall?.copyWith(color: p.ink3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  for (var i = 0; i < state.habits.length; i++) ...[
                    StaggeredEntrance(
                      delay: Duration(milliseconds: 155 + i * 40),
                      child: HabitRowCard(
                        item: state.habits[i],
                        heroPrefix: 'today-habit',
                        onTap: () => context.push(
                          Routes.habitDetailPath(state.habits[i].habit.id),
                          extra: ('today-habit', state.habits[i].habit),
                        ),
                        onToggle: () => context.read<TodayBloc>().add(
                          TodayHabitToggled(state.habits[i].habit.id),
                        ),
                        onIncrement: () => context.read<TodayBloc>().add(
                          TodayHabitCountChanged(
                            habitId: state.habits[i].habit.id,
                            delta: 1,
                          ),
                        ),
                        onDecrement: () => context.read<TodayBloc>().add(
                          TodayHabitCountChanged(
                            habitId: state.habits[i].habit.id,
                            delta: -1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                  ],
                  if (state.recommendedSession != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 300),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(l10n.recommendedAudio, style: text.labelSmall),
                          const SizedBox(height: AppSpacing.sm + 2),
                          SessionCard(
                            session: state.recommendedSession!,
                            heroPrefix: 'today-session',
                            emphasized: true,
                            onTap: () => context.push(
                              Routes.playerPath(state.recommendedSession!.id),
                              extra: (
                                'today-session',
                                state.recommendedSession!,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Divider(height: 1, color: p.line),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.dailyAffirmation,
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: p.ink2,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _ProgressSummaryCard extends StatelessWidget {
  const _ProgressSummaryCard({required this.state, required this.palette});
  final TodayState state;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final pct = (state.completionRatio * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: palette.line),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: state.completionRatio),
            duration: const Duration(milliseconds: 620),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) => SizedBox(
              width: 66,
              height: 66,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: const Size.square(66),
                    painter: _PaceRingPainter(
                      progress: value,
                      trackColor: palette.surface3,
                      accentColor: palette.accent,
                    ),
                  ),
                  Text(
                    '$pct%',
                    style: text.titleLarge?.copyWith(
                      fontSize: 17,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.todaysPace, style: text.labelSmall),
                const SizedBox(height: 4),
                Text(
                  l10n.ritualsCompleteCount(
                    state.completedCount,
                    state.habits.length,
                  ),
                  style: text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.mindfulMinutesLogged(state.mindfulMinutesToday),
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _PaceRingPainter extends CustomPainter {
  const _PaceRingPainter({
    required this.progress,
    required this.trackColor,
    required this.accentColor,
  });

  final double progress;
  final Color trackColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      progress * math.pi * 2,
      false,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PaceRingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.accentColor != accentColor;
}
