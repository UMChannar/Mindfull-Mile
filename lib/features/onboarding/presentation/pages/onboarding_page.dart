import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/router/routes.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/editorial_icons.dart';
import 'package:mindful_mile/features/onboarding/presentation/bloc/onboarding_cubit.dart';

final class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OnboardingCubit>(),
      child: const _OnboardingView(),
    );
  }
}

final class _OnboardingView extends StatelessWidget {
  const _OnboardingView();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return BlocListener<OnboardingCubit, OnboardingState>(
      listenWhen: (prev, curr) => curr.status == OnboardingStatus.completed,
      listener: (context, state) => context.go(Routes.today),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            child: BlocBuilder<OnboardingCubit, OnboardingState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StepProgressBar(step: state.step),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: switch (state.step) {
                          0 => const _WelcomeStep(key: ValueKey('step-0')),
                          1 => _IntentionStep(
                            key: const ValueKey('step-1'),
                            selected: state.selectedGoals,
                          ),
                          _ => _CadenceStep(
                            key: const ValueKey('step-2'),
                            reminderTime: state.reminderTime,
                          ),
                        },
                      ),
                    ),
                    _OnboardingActions(
                      step: state.step,
                      isSaving: state.status == OnboardingStatus.saving,
                      palette: p,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

final class _StepProgressBar extends StatelessWidget {
  const _StepProgressBar({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: List.generate(3, (index) {
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            height: 2,
            margin: EdgeInsets.only(right: index < 2 ? AppSpacing.sm : 0),
            color: index <= step ? p.accent : p.surface3,
          ),
        );
      }),
    );
  }
}

final class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConcentricMark(
                  lineColor: p.line,
                  accentColor: p.accent,
                  size: 108,
                ),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  l10n.onboardingBrand,
                  style: text.labelSmall?.copyWith(color: p.accent),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.onboardingHeadline, style: text.displayMedium),
                const SizedBox(height: AppSpacing.lg),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: Text(l10n.onboardingSubtitle, style: text.bodyMedium),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _IntentionStep extends StatelessWidget {
  const _IntentionStep({required this.selected, super.key});
  final Set<String> selected;

  static const _options = [
    ('Stillness', 'Short breathing pauses between tasks'),
    ('Better Sleep', 'Evening wind-down & quiet audio'),
    ('Daily Rituals', 'Consistent habits without pressure'),
    ('Emotional Clarity', 'Track mood patterns over time'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingIntentionEyebrow, style: text.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.onboardingIntentionTitle, style: text.headlineLarge),
          const SizedBox(height: AppSpacing.xl),
          Divider(height: 1, color: p.line),
          for (final (title, subtitle) in _options) ...[
            InkWell(
              onTap: () => context.read<OnboardingCubit>().toggleGoal(title),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: text.titleMedium),
                          const SizedBox(height: 2),
                          Text(subtitle, style: text.bodySmall),
                        ],
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected.contains(title)
                            ? p.accent
                            : Colors.transparent,
                        border: Border.all(
                          color: selected.contains(title) ? p.accent : p.ink3,
                        ),
                      ),
                      child: selected.contains(title)
                          ? const Icon(
                              Icons.check,
                              size: 13,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: p.line),
          ],
        ],
      ),
    );
  }
}

final class _CadenceStep extends StatelessWidget {
  const _CadenceStep({required this.reminderTime, super.key});
  final String reminderTime;

  static const _times = ['07:30', '08:00', '21:30'];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.onboardingCadenceEyebrow, style: text.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.onboardingCadenceTitle, style: text.headlineLarge),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: p.line),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.onboardingDailyCheckIn, style: text.titleMedium),
                    Text(
                      reminderTime,
                      style: text.bodySmall?.copyWith(color: p.accent),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    for (var i = 0; i < _times.length; i++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i < _times.length - 1 ? AppSpacing.sm : 0,
                          ),
                          child: OutlinedButton(
                            onPressed: () => context
                                .read<OnboardingCubit>()
                                .selectReminderTime(_times[i]),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: reminderTime == _times[i]
                                  ? p.ink
                                  : Colors.transparent,
                              foregroundColor: reminderTime == _times[i]
                                  ? p.bg
                                  : p.ink2,
                              side: BorderSide(color: p.line),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                              ),
                            ),
                            child: Text(_times[i]),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: p.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.onboardingIncludedRituals, style: text.labelSmall),
                const SizedBox(height: AppSpacing.md),
                const _StarterRow('Quiet Sitting', '10 min · Daily'),
                Divider(height: AppSpacing.lg, color: p.line),
                const _StarterRow('Water Intake', '8 cups · Count'),
                Divider(height: AppSpacing.lg, color: p.line),
                const _StarterRow('Evening Walk', '20 min · Daily'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final class _StarterRow extends StatelessWidget {
  const _StarterRow(this.title, this.meta);
  final String title;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: text.bodyMedium?.copyWith(color: context.palette.ink),
        ),
        Text(meta, style: text.bodySmall),
      ],
    );
  }
}

final class _OnboardingActions extends StatelessWidget {
  const _OnboardingActions({
    required this.step,
    required this.isSaving,
    required this.palette,
  });

  final int step;
  final bool isSaving;
  final EditorialPalette palette;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OnboardingCubit>();

    if (step == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: isSaving ? null : cubit.nextStep,
            style: FilledButton.styleFrom(
              backgroundColor: palette.ink,
              foregroundColor: palette.bg,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              shape: const StadiumBorder(),
            ),
            child: Text(l10n.onboardingBegin),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: isSaving ? null : cubit.completeOnboarding,
            style: TextButton.styleFrom(foregroundColor: palette.ink2),
            child: Text(l10n.onboardingSkip),
          ),
        ],
      );
    }

    return Row(
      children: [
        OutlinedButton(
          onPressed: isSaving ? null : cubit.previousStep,
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.ink2,
            side: BorderSide(color: palette.line),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.lg,
            ),
            shape: const StadiumBorder(),
          ),
          child: Text(l10n.onboardingBack),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilledButton(
            onPressed: isSaving
                ? null
                : (step == 2 ? cubit.completeOnboarding : cubit.nextStep),
            style: FilledButton.styleFrom(
              backgroundColor: step == 2 ? palette.accent : palette.ink,
              foregroundColor: step == 2 ? Colors.white : palette.bg,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              shape: const StadiumBorder(),
            ),
            child: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    step == 2 ? l10n.onboardingEnter : l10n.onboardingContinue,
                  ),
          ),
        ),
      ],
    );
  }
}
