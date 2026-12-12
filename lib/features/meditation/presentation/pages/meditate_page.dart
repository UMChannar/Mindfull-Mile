import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/router/routes.dart';
import 'package:mindful_mile/core/theme/app_spacing.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/async_state_views.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/meditation/presentation/bloc/session_library_cubit.dart';
import 'package:mindful_mile/features/meditation/presentation/widgets/session_card.dart';

final class MeditatePage extends StatelessWidget {
  const MeditatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SessionLibraryCubit>()..load(),
      child: const _MeditateView(),
    );
  }
}

final class _MeditateView extends StatelessWidget {
  const _MeditateView();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<SessionLibraryCubit, SessionLibraryState>(
          builder: (context, state) {
            if (state.status == SessionLibraryStatus.initial ||
                state.status == SessionLibraryStatus.loading) {
              return const LoadingView();
            }
            if (state.status == SessionLibraryStatus.failure) {
              return ErrorView(
                message: state.failure?.message ?? 'Could not load sessions.',
                onRetry: () => context.read<SessionLibraryCubit>().load(),
              );
            }
            if (state.status == SessionLibraryStatus.empty) {
              return const EmptyView(
                title: 'No sessions found',
                subtitle: 'Check back soon for calm guided audio.',
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.xxl,
              ),
              itemCount: state.sessions.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? AppSpacing.xl : AppSpacing.md),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return StaggeredEntrance(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.audioLibraryEyebrow, style: text.labelSmall),
                        const SizedBox(height: 2),
                        Text(
                          l10n.guidedSessionsTitle,
                          style: text.headlineLarge,
                        ),
                      ],
                    ),
                  );
                }
                final session = state.sessions[index - 1];
                return StaggeredEntrance(
                  delay: Duration(milliseconds: 50 + (index - 1) * 55),
                  child: SessionCard(
                    session: session,
                    heroPrefix: 'meditate-list',
                    onTap: () => context.push(
                      Routes.playerPath(session.id),
                      extra: ('meditate-list', session),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
