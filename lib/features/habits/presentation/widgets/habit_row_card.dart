import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/widgets/editorial_icons.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';

final class HabitRowCard extends StatelessWidget {
  const HabitRowCard({
    required this.item,
    required this.onTap,
    required this.onToggle,
    required this.onIncrement,
    required this.onDecrement,
    this.heroPrefix = 'habit',
    super.key,
  });

  final HabitWithProgress item;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final String heroPrefix;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final habit = item.habit;
    final done = item.isCompleted;

    return Hero(
      tag: '$heroPrefix-${habit.id}',
      flightShuttleBuilder: editorialHeroFlightShuttle,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: p.line),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: p.surface2,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    habitIconFromKey(habit.icon),
                    size: 18,
                    color: done ? p.accent : p.ink2,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              habit.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: done
                                    ? p.ink.withValues(alpha: 0.55)
                                    : p.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${item.currentStreak}d',
                            style: text.bodySmall?.copyWith(
                              color: p.ink3,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      if (habit.type == HabitType.count)
                        _SegmentedCountBar(
                          count: item.todayValue,
                          target: habit.target,
                          palette: p,
                        )
                      else
                        Text(
                          habit.meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: p.ink3),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                if (habit.type == HabitType.check)
                  _CheckCircleButton(
                    checked: done,
                    palette: p,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onToggle();
                    },
                  )
                else
                  _CountStepper(
                    palette: p,
                    onDecrement: () {
                      HapticFeedback.selectionClick();
                      onDecrement();
                    },
                    onIncrement: () {
                      HapticFeedback.lightImpact();
                      onIncrement();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _SegmentedCountBar extends StatelessWidget {
  const _SegmentedCountBar({
    required this.count,
    required this.target,
    required this.palette,
  });

  final int count;
  final int target;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final segments = target.clamp(1, 12);
    final filled = target <= 12
        ? count.clamp(0, segments)
        : ((count / target) * segments).round().clamp(0, segments);

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(segments, (i) {
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  height: 3,
                  margin: EdgeInsets.only(right: i < segments - 1 ? 3 : 0),
                  decoration: BoxDecoration(
                    color: i < filled ? palette.accent : palette.surface3,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$count/$target',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: palette.ink2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

final class _CheckCircleButton extends StatelessWidget {
  const _CheckCircleButton({
    required this.checked,
    required this.palette,
    required this.onTap,
  });

  final bool checked;
  final EditorialPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      checked: checked,
      label: 'Toggle ritual completion',
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: AnimatedScale(
              scale: checked ? 1.0 : 0.94,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: checked ? palette.accent : Colors.transparent,
                  border: Border.all(
                    color: checked ? palette.accent : palette.ink3,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: checked
                      ? const Icon(
                          Icons.check,
                          key: ValueKey('checked'),
                          size: 15,
                          color: Colors.white,
                        )
                      : const SizedBox.shrink(key: ValueKey('unchecked')),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _CountStepper extends StatelessWidget {
  const _CountStepper({
    required this.palette,
    required this.onDecrement,
    required this.onIncrement,
  });

  final EditorialPalette palette;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MiniCircleBtn(
          icon: Icons.remove,
          bg: Colors.transparent,
          fg: palette.ink2,
          borderColor: palette.line,
          onTap: onDecrement,
        ),
        const SizedBox(width: 6),
        _MiniCircleBtn(
          icon: Icons.add,
          bg: palette.ink,
          fg: palette.bg,
          borderColor: palette.ink,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

final class _MiniCircleBtn extends StatelessWidget {
  const _MiniCircleBtn({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.borderColor,
    required this.onTap,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: bg,
          border: Border.all(color: borderColor),
        ),
        child: Icon(icon, size: 14, color: fg),
      ),
    );
  }
}
