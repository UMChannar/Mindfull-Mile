import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/router/routes.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/async_state_views.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/presentation/bloc/habits_bloc.dart';
import 'package:mindful_mile/features/habits/presentation/widgets/habit_row_card.dart';

final class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HabitsBloc>()..add(const HabitsSubscriptionRequested()),
      child: const _HabitsView(),
    );
  }
}

final class _HabitsView extends StatelessWidget {
  const _HabitsView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HabitsBloc, HabitsState>(
          builder: (context, state) {
            if (state.status == HabitsStatus.initial ||
                state.status == HabitsStatus.loading) {
              return const LoadingView();
            }
            if (state.status == HabitsStatus.failure) {
              return ErrorView(
                message: state.failure?.message ?? 'Could not load rituals.',
                onRetry: () => context.read<HabitsBloc>().add(
                  const HabitsSubscriptionRequested(),
                ),
              );
            }

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.lg,
                    AppSpacing.xl,
                    AppSpacing.md,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.consistencyEyebrow,
                                  style: text.labelSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n.dailyRitualsTitle,
                                  style: text.headlineLarge,
                                ),
                              ],
                            ),
                            OutlinedButton(
                              onPressed: () => _showCreateSheet(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: p.ink,
                                backgroundColor: p.surface,
                                side: BorderSide(color: p.line),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                  vertical: AppSpacing.sm,
                                ),
                              ),
                              child: Text(l10n.newHabitButton),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _WeekStrip(palette: p),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          l10n.tapRowForDetail.toUpperCase(),
                          style: text.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.status == HabitsStatus.empty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyView(
                      title: l10n.emptyHabitsTitle,
                      subtitle: l10n.emptyHabitsSubtitle,
                      actionLabel: l10n.newHabitButton,
                      onAction: () => _showCreateSheet(context),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      0,
                      AppSpacing.xl,
                      AppSpacing.xxl,
                    ),
                    sliver: SliverList.separated(
                      itemCount: state.habits.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm + 2),
                      itemBuilder: (context, index) {
                        final item = state.habits[index];
                        return StaggeredEntrance(
                          delay: Duration(milliseconds: 60 + index * 45),
                          child: HabitRowCard(
                            item: item,
                            heroPrefix: 'habits-list',
                            onTap: () => context.push(
                              Routes.habitDetailPath(item.habit.id),
                              extra: ('habits-list', item.habit),
                            ),
                            onToggle: () => context.read<HabitsBloc>().add(
                              HabitToggled(item.habit.id),
                            ),
                            onIncrement: () => context.read<HabitsBloc>().add(
                              HabitCountChanged(
                                habitId: item.habit.id,
                                delta: 1,
                              ),
                            ),
                            onDecrement: () => context.read<HabitsBloc>().add(
                              HabitCountChanged(
                                habitId: item.habit.id,
                                delta: -1,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _showCreateSheet(BuildContext context) async {
    final bloc = context.read<HabitsBloc>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CreateHabitSheet(bloc: bloc),
    );
  }
}

final class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.palette});
  final EditorialPalette palette;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final todayIdx = DateTime.now().weekday - 1;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: palette.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_days.length, (i) {
          final isToday = i == todayIdx;
          final isPast = i < todayIdx;
          return Column(
            children: [
              Text(
                _days[i],
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(letterSpacing: 0),
              ),
              const SizedBox(height: 6),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isToday
                      ? palette.accent
                      : (isPast ? palette.surface2 : Colors.transparent),
                  border: Border.all(
                    color: isToday ? palette.accent : palette.line,
                  ),
                ),
                child: (isToday || isPast)
                    ? Center(
                        child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isToday ? Colors.white : palette.ink2,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          );
        }),
      ),
    );
  }
}

final class _CreateHabitSheet extends StatefulWidget {
  const _CreateHabitSheet({required this.bloc});
  final HabitsBloc bloc;

  @override
  State<_CreateHabitSheet> createState() => _CreateHabitSheetState();
}

final class _CreateHabitSheetState extends State<_CreateHabitSheet> {
  final _nameController = TextEditingController();
  final _unitController = TextEditingController(text: 'times');
  HabitType _type = HabitType.check;
  int _target = 5;
  String _icon = 'pen';

  static const _iconChoices = ['moon', 'drop', 'walk', 'book', 'pen', 'sun'];

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.createHabitTitle, style: text.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.habitNameLabel,
              hintText: l10n.habitNameHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<HabitType>(
            segments: [
              ButtonSegment(
                value: HabitType.check,
                label: Text(l10n.habitTypeCheck),
              ),
              ButtonSegment(
                value: HabitType.count,
                label: Text(l10n.habitTypeCount),
              ),
            ],
            selected: {_type},
            onSelectionChanged: (v) => setState(() => _type = v.first),
          ),
          if (_type == HabitType.count) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Text(
                  '${l10n.habitTargetLabel}: $_target',
                  style: text.bodyMedium,
                ),
                Expanded(
                  child: Slider(
                    value: _target.toDouble(),
                    min: 2,
                    max: 20,
                    divisions: 18,
                    activeColor: p.accent,
                    onChanged: (v) => setState(() => _target = v.round()),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: _iconChoices.map((k) {
              final sel = _icon == k;
              return ChoiceChip(
                label: Text(k),
                selected: sel,
                onSelected: (_) => setState(() => _icon = k),
              );
            }).toList(),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: () {
              if (_nameController.text.trim().isEmpty) return;
              widget.bloc.add(
                HabitCreated(
                  name: _nameController.text.trim(),
                  icon: _icon,
                  type: _type,
                  target: _type == HabitType.check ? 1 : _target,
                  unit: _unitController.text.trim(),
                  meta: 'Daily',
                ),
              );
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: p.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              shape: const StadiumBorder(),
            ),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
