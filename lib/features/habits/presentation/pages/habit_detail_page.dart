import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/async_state_views.dart';
import 'package:mindful_mile/core/widgets/editorial_icons.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/presentation/bloc/habit_detail_cubit.dart';

final class HabitDetailPage extends StatelessWidget {
  const HabitDetailPage({
    required this.habitId,
    this.heroPrefix = 'habit',
    this.previewHabit,
    super.key,
  });

  final String habitId;
  final String heroPrefix;
  final Habit? previewHabit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HabitDetailCubit>()..load(habitId),
      child: _HabitDetailView(
        habitId: habitId,
        heroPrefix: heroPrefix,
        previewHabit: previewHabit,
      ),
    );
  }
}

final class _HabitDetailView extends StatelessWidget {
  const _HabitDetailView({
    required this.habitId,
    required this.heroPrefix,
    required this.previewHabit,
  });

  final String habitId;
  final String heroPrefix;
  final Habit? previewHabit;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HabitDetailCubit, HabitDetailState>(
          builder: (context, state) {
            final habit = state.detail?.habit ?? previewHabit;

            if (state.status == HabitDetailStatus.failure && habit == null) {
              return ErrorView(
                message: state.failure?.message ?? 'Could not load ritual.',
                onRetry: () => context.read<HabitDetailCubit>().load(habitId),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      EditorialCircleButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      Text(l10n.ritualHistoryTitle, style: text.labelSmall),
                      EditorialCircleButton(
                        icon: Icons.delete_outline,
                        tooltip: l10n.delete,
                        onTap: () async {
                          final deleted = await context
                              .read<HabitDetailCubit>()
                              .delete(habitId);
                          if (deleted && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (habit != null)
                    Hero(
                      tag: '$heroPrefix-${habit.id}',
                      flightShuttleBuilder: editorialHeroFlightShuttle,
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: p.line)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: p.surface,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md + 4,
                                  ),
                                  border: Border.all(color: p.line),
                                ),
                                child: Icon(
                                  habitIconFromKey(habit.icon),
                                  color: p.accent,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(habit.name, style: text.headlineLarge),
                                    const SizedBox(height: 2),
                                    Text(habit.meta, style: text.bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (state.detail != null) ...[
                    StaggeredEntrance(
                      delay: const Duration(milliseconds: 90),
                      child: _StatsRow(detail: state.detail!, palette: p),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _CascadingHeatmapCard(
                      levels: state.detail!.heatmapLevels,
                      palette: p,
                    ),
                  ] else
                    const SizedBox(height: 180, child: LoadingView()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.detail, required this.palette});
  final HabitDetailData detail;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg + 2),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _MetricCell(
              value: '${detail.currentStreak}',
              label: l10n.currentStreakLabel,
              valueColor: palette.accent,
              text: text,
            ),
          ),
          Container(width: 1, height: 36, color: palette.line),
          Expanded(
            child: _MetricCell(
              value: '${detail.bestStreak}',
              label: l10n.bestStreakLabel,
              valueColor: palette.ink,
              text: text,
            ),
          ),
          Container(width: 1, height: 36, color: palette.line),
          Expanded(
            child: _MetricCell(
              value: '${detail.thirtyDayPercent}%',
              label: l10n.thirtyDayLabel,
              valueColor: palette.ink,
              text: text,
            ),
          ),
        ],
      ),
    );
  }
}

final class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.value,
    required this.label,
    required this.valueColor,
    required this.text,
  });

  final String value;
  final String label;
  final Color valueColor;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: text.headlineLarge?.copyWith(color: valueColor)),
        const SizedBox(height: 2),
        Text(label, style: text.labelSmall),
      ],
    );
  }
}

/// Cascading diagonal wave reveal for the 12-week heatmap matching v3 design.
final class _CascadingHeatmapCard extends StatefulWidget {
  const _CascadingHeatmapCard({required this.levels, required this.palette});
  final List<int> levels;
  final EditorialPalette palette;

  @override
  State<_CascadingHeatmapCard> createState() => _CascadingHeatmapCardState();
}

final class _CascadingHeatmapCardState extends State<_CascadingHeatmapCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final p = widget.palette;
    final shades = [
      p.surface2,
      p.accent.withValues(alpha: 0.28),
      p.accent.withValues(alpha: 0.62),
      p.accent,
    ];

    final now = DateTime.now();
    final startMonth = DateFormat('MMM')
        .format(now.subtract(const Duration(days: 83)));
    final endMonth = DateFormat('MMM').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.twelveWeekHeatmap, style: text.labelSmall),
            Text(
              '$startMonth — $endMonth',
              style: text.bodySmall?.copyWith(color: p.ink3, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AnimatedBuilder(
          animation: _controller,
          builder: (_, _) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 12,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
              ),
              itemCount: widget.levels.length,
              itemBuilder: (context, index) {
                final col = index % 12;
                final row = index ~/ 12;
                final diag = (col + row) / 18.0; // 0..1 diagonal wave
                final start = (diag * 0.55).clamp(0.0, 0.7);
                final end = (start + 0.30).clamp(0.0, 1.0);
                final t = Curves.easeOutBack.transform(
                  ((_controller.value - start) / (end - start)).clamp(0.0, 1.0),
                );
                final level = widget.levels[index].clamp(0, 3);
                return Opacity(
                  opacity: t.clamp(0.0, 1.0),
                  child: Transform.scale(
                    scale: 0.45 + 0.55 * t,
                    child: Container(
                      decoration: BoxDecoration(
                        color: shades[level],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
