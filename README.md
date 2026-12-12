<div align="center">

<img src="assets/images/app_icon.png" width="96" alt="Mindfull Mile app icon">

# Mindfull Mile

**An offline-first daily wellness companion uniting habits with consistency heatmaps, paced breathing studio, mood tracking & trend charts, and a guided meditation player with an ambient sound mixer.**

![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white)
![Architecture](https://img.shields.io/badge/Clean%20Architecture-BLoC-D97757)
![Platforms](https://img.shields.io/badge/platform-iOS%20%7C%20Android-1A1816)
![Tests](https://img.shields.io/badge/tests-14%20passing-brightgreen)
![License: MIT](https://img.shields.io/badge/license-MIT-green)

</div>

## Screenshots

| Onboarding | Today (Dark) | Today (Light) | Daily Rituals |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/onboarding.png" width="200"> | <img src="docs/screenshots/today_dark.png" width="200"> | <img src="docs/screenshots/today_light.png" width="200"> | <img src="docs/screenshots/habits.png" width="200"> |

| Ritual Heatmap | Breathing Studio | Meditation Player | Mood & Patterns |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/habit_heatmap.png" width="200"> | <img src="docs/screenshots/breathing.png" width="200"> | <img src="docs/screenshots/player.png" width="200"> | <img src="docs/screenshots/mood.png" width="200"> |

## Features

**Onboarding & Daily Today Hub**
- 3-step editorial onboarding (welcome emblem, multi-select wellness intentions, daily check-in cadence) that seeds a realistic starter routine on first launch.
- Time-of-day greeting, overall streak counter, animated daily pace ring, 1-tap bespoke vector mood check-in, today's habits checklist, recommended guided audio card, and daily affirmation.
- Instant **Carbon Dark** (`#11100E`) and **Paper Light** (`#F5F2EB`) editorial theme switching with terracotta accents (`#D97757`) and serif display typography.

**Habits & 12-Week Consistency Heatmaps**
- Supports both **check** habits (tap to complete/undo with spring micro-motion) and **count** habits (segmented pip progress bars with `−`/`+` steppers).
- Create and delete custom rituals with frequency-aware `HabitScheduler` and pure-Dart `StreakCalculator` (current streak, best streak, 30-day %, and overall streak).
- Shared-element `Hero` transition from any habit row into **Ritual History**, revealing a diagonally cascading 12-week terracotta completion heatmap.

**Breathing Studio (60fps Harmonic Canvas)**
- Three guided breathing patterns: **Box (4·4·4·4)**, **4·7·8**, and **Coherent (5·5)**.
- Custom 60fps `CustomPainter` + `Ticker` harmonic concentric wave sculpture with smooth sine easing, continuous outer progress arc, phase-transition ripple, and `HapticFeedback` on phase changes.

**Mood Tracking, Curves & Insights**
- Custom thin-stroke 5-point vector mood scale (`Heavy` → `Bright`) with selectable context tags (`Sleep`, `Walk`, `Work`, `Family`, `Reading`, `Solitude`).
- Animated self-drawing `PathMetrics` Bézier mood trajectory chart (`7D` / `30D` toggle), Monday-first terracotta intensity calendar (`table_calendar`), and automatic correlation insights comparing mood on meditation vs. non-meditation days.

**Guided Meditation Player & Ambient Sound Mixer**
- Bundled offline audio library (`assets/content/sessions.json` + local WAV loops) seeded into SQLite.
- Shared-element `Hero` transition into the full-screen **Meditation Player** featuring a rotating fine-line acoustic disc, live 7-bar equalizer, interactive scrubber, `±15s` skip controls, automatic session logging at ≥80% completion, and a 4-channel **Ambient Mix** grid (`Rain`, `Hearth`, `Wind`, `Brown`).

## Local-First Architecture

Everything runs cleanly on-device with zero backend setup required:
- **SQLite (`sqflite`)** is the single local source of truth for `habits`, `habit_logs`, `mood_entries`, `sessions`, and `session_logs` with versioned schema migrations (`v1`), soft deletes, sync-ready metadata columns, and reactive table updates via `DbChangeNotifier`.
- **`shared_preferences`** stores non-sensitive preferences (onboarding status, user display name, theme mode, reminder time, and demo seed state).
- All date boundaries use local calendar date keys (`YYYY-MM-DD`) behind an injectable `Clock` for deterministic testing.

## Tech Stack & Folder Structure

- **Framework:** Flutter (Dart 3 sealed classes, pattern matching, records)
- **Architecture:** Feature-first Clean Architecture (`presentation → domain ← data`)
- **State Management:** `flutter_bloc` + `bloc_concurrency` (`restartable`, `droppable`, `sequential`)
- **Navigation & DI:** `go_router` (`StatefulShellRoute.indexedStack` + onboarding redirect + Hero routes) · `get_it`
- **Storage & Audio:** `sqflite`, `shared_preferences`, `just_audio`
- **Charts, Typography & i18n:** `fl_chart`, `table_calendar`, `google_fonts`, `flutter_localizations` (ARB)
- **Testing:** `flutter_test`, `bloc_test`, `mocktail`, `sqflite_common_ffi` (14 unit, SQLite datasource, and bloc tests)

```
lib/
├── main.dart / bootstrap.dart / app.dart
├── l10n/                  ARB localization (app_en.arb)
├── core/
│   ├── constants/         db_tables.dart
│   ├── database/          app_database.dart, migrations.dart, demo_seeder.dart, db_change_notifier.dart
│   ├── di/                injection.dart (get_it)
│   ├── error/             exceptions.dart, failures.dart, result.dart (guard)
│   ├── router/            app_router.dart, routes.dart
│   ├── services/          audio_player_service.dart (just_audio + ambient mixer)
│   ├── storage/           preferences_service.dart
│   ├── theme/             app_colors.dart, app_spacing.dart, app_theme.dart, theme_cubit.dart
│   ├── usecase/           usecase.dart
│   ├── utils/             clock.dart, app_logger.dart, extensions/
│   └── widgets/           editorial_icons.dart, motion_widgets.dart, async_state_views.dart
└── features/
    ├── onboarding/        3-step editorial onboarding & starter routine seeding
    ├── today/             daily greeting, pace ring, streak, quick mood, rituals & featured session
    ├── habits/            CRUD, HabitScheduler, StreakCalculator, Hero Ritual History & 12-week heatmap
    ├── breathing/         Box / 4-7-8 / Coherent engine & 60fps HarmonicBreathingPainter
    ├── meditation/        seeded session library, Hero full-screen player & 4-channel AmbientMixerCubit
    └── mood/              5-point mood logger, InsightsCalculator, animated Bézier curve & calendar
```

## Getting Started

Prerequisite: the [Flutter](https://docs.flutter.dev/get-started/install) stable SDK.

```sh
flutter pub get
flutter gen-l10n
flutter run
```

Quality checks:

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## License

Released under the [MIT License](LICENSE).
