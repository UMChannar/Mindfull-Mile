import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mindful_mile/core/router/routes.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/core/theme/app_colors.dart';
import 'package:mindful_mile/core/utils/extensions/l10n_ext.dart';
import 'package:mindful_mile/core/widgets/motion_widgets.dart';
import 'package:mindful_mile/features/breathing/presentation/pages/breathing_page.dart';
import 'package:mindful_mile/features/habits/domain/entities/habit.dart';
import 'package:mindful_mile/features/habits/presentation/pages/habit_detail_page.dart';
import 'package:mindful_mile/features/habits/presentation/pages/habits_page.dart';
import 'package:mindful_mile/features/meditation/domain/entities/meditation_session.dart';
import 'package:mindful_mile/features/meditation/presentation/pages/meditate_page.dart';
import 'package:mindful_mile/features/meditation/presentation/pages/player_page.dart';
import 'package:mindful_mile/features/mood/presentation/pages/mood_page.dart';
import 'package:mindful_mile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mindful_mile/features/today/presentation/pages/today_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter(PreferencesService prefs) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: prefs.onboardingSeen ? Routes.today : Routes.onboarding,
    redirect: (context, state) {
      final seen = prefs.onboardingSeen;
      final onOnboarding = state.matchedLocation == Routes.onboarding;
      if (!seen && !onOnboarding) return Routes.onboarding;
      if (seen && onOnboarding) return Routes.today;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (context, state) => const TodayPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.habits,
                builder: (context, state) => const HabitsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.breathing,
                builder: (context, state) => const BreathingPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.meditate,
                builder: (context, state) => const MeditatePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.mood,
                builder: (context, state) => const MoodPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.habitDetail,
        pageBuilder: (context, state) {
          final id = state.pathParameters['habitId']!;
          final extra = state.extra as (String, Habit)?;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 420),
            reverseTransitionDuration: const Duration(milliseconds: 340),
            child: HabitDetailPage(
              habitId: id,
              heroPrefix: extra?.$1 ?? 'habit',
              previewHabit: extra?.$2,
            ),
            transitionsBuilder: (_, animation, _, child) => FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            ),
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: Routes.player,
        pageBuilder: (context, state) {
          final id = state.pathParameters['sessionId']!;
          final extra = state.extra as (String, MeditationSession)?;
          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 440),
            reverseTransitionDuration: const Duration(milliseconds: 360),
            child: PlayerPage(
              sessionId: id,
              heroPrefix: extra?.$1 ?? 'session',
              previewSession: extra?.$2,
            ),
            transitionsBuilder: (_, animation, _, child) => FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            ),
          );
        },
      ),
    ],
  );
}

final class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final items = [
      (Icons.wb_sunny_outlined, l10n.navToday),
      (Icons.check_box_outlined, l10n.navHabits),
      (Icons.radio_button_checked_outlined, l10n.navBreathe),
      (Icons.headphones_outlined, l10n.navListen),
      (Icons.insights_outlined, l10n.navMood),
    ];

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: p.bg,
          border: Border(top: BorderSide(color: p.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(items.length, (index) {
                final active = navigationShell.currentIndex == index;
                final (icon, label) = items[index];
                return Expanded(
                  child: InkWell(
                    onTap: () => navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (index == 4)
                            MoodNavIcon(color: active ? p.ink : p.ink3)
                          else
                            Icon(
                              icon,
                              size: 20,
                              color: active ? p.ink : p.ink3,
                            ),
                          const SizedBox(height: 3),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: active ? p.ink : p.ink3,
                              fontWeight: active
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 3),
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 200),
                            opacity: active ? 1 : 0,
                            child: Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
