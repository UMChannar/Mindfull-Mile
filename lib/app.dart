import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mindful_mile/core/di/injection.dart';
import 'package:mindful_mile/core/router/app_router.dart';
import 'package:mindful_mile/core/storage/preferences_service.dart';
import 'package:mindful_mile/core/theme/app_theme.dart';
import 'package:mindful_mile/core/theme/theme_cubit.dart';
import 'package:mindful_mile/l10n/app_localizations.dart';

final class MindfulMileApp extends StatefulWidget {
  const MindfulMileApp({super.key});

  @override
  State<MindfulMileApp> createState() => _MindfulMileAppState();
}

final class _MindfulMileAppState extends State<MindfulMileApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(sl<PreferencesService>());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>.value(
      value: sl<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            title: 'Mindfull Mile',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeMode,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
