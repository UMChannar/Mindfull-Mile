// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mindfull Mile';

  @override
  String get navToday => 'Today';

  @override
  String get navHabits => 'Habits';

  @override
  String get navBreathe => 'Breathe';

  @override
  String get navListen => 'Listen';

  @override
  String get navMood => 'Mood';

  @override
  String get onboardingBrand => 'MINDFULL MILE';

  @override
  String get onboardingHeadline => 'A quieter way\nto move through\nyour day.';

  @override
  String get onboardingSubtitle =>
      'Daily rituals, paced breathing, mood reflections, and calm audio — stored privately on your device.';

  @override
  String get onboardingBegin => 'Begin';

  @override
  String get onboardingSkip => 'Skip setup';

  @override
  String get onboardingIntentionEyebrow => '02 / INTENTION';

  @override
  String get onboardingIntentionTitle => 'What would you like\nmore of?';

  @override
  String get onboardingCadenceEyebrow => '03 / CADENCE';

  @override
  String get onboardingCadenceTitle => 'Your starter routine\nis ready.';

  @override
  String get onboardingDailyCheckIn => 'Daily check-in';

  @override
  String get onboardingIncludedRituals => 'INCLUDED RITUALS';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingEnter => 'Enter Mindfull Mile';

  @override
  String greetingMorning(String name) {
    return 'Good morning,\n$name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon,\n$name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening,\n$name';
  }

  @override
  String get todaysPace => 'TODAY\'S PACE';

  @override
  String ritualsCompleteCount(int done, int total) {
    return '$done of $total rituals complete';
  }

  @override
  String mindfulMinutesLogged(int minutes) {
    return '$minutes mindful minutes logged';
  }

  @override
  String get checkInLabel => 'CHECK-IN';

  @override
  String get checkInPrompt => 'How do you feel?';

  @override
  String get checkInRecorded => 'Recorded';

  @override
  String get ritualsLabel => 'RITUALS';

  @override
  String get tapRowForDetail => 'Tap row for history';

  @override
  String get recommendedAudio => 'RECOMMENDED AUDIO';

  @override
  String get dailyAffirmation => '“Quiet the mind, and the soul will speak.”';

  @override
  String get consistencyEyebrow => 'CONSISTENCY';

  @override
  String get dailyRitualsTitle => 'Daily Rituals';

  @override
  String get newHabitButton => '+ New';

  @override
  String get createHabitTitle => 'New Ritual';

  @override
  String get habitNameLabel => 'Ritual name';

  @override
  String get habitNameHint => 'e.g. Evening Journal';

  @override
  String get habitTypeCheck => 'Check';

  @override
  String get habitTypeCount => 'Count';

  @override
  String get habitTargetLabel => 'Daily target';

  @override
  String get habitUnitLabel => 'Unit';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get ritualHistoryTitle => 'RITUAL HISTORY';

  @override
  String get currentStreakLabel => 'CURRENT';

  @override
  String get bestStreakLabel => 'BEST';

  @override
  String get thirtyDayLabel => '30-DAY';

  @override
  String get twelveWeekHeatmap => '12-WEEK HEATMAP';

  @override
  String get pacedBreathEyebrow => 'PACED BREATH';

  @override
  String get breathPause => 'Pause';

  @override
  String get breathResume => 'Resume';

  @override
  String get breathStart => 'Start';

  @override
  String get breathReset => 'Reset';

  @override
  String breathSessionSaved(int minutes) {
    return 'Breathing session logged (+$minutes min)';
  }

  @override
  String get audioLibraryEyebrow => 'AUDIO LIBRARY';

  @override
  String get guidedSessionsTitle => 'Guided Sessions';

  @override
  String get ambientMixLabel => 'AMBIENT MIX';

  @override
  String get reflectionEyebrow => 'REFLECTION';

  @override
  String get moodAndPatternsTitle => 'Mood & Patterns';

  @override
  String get saveEntryButton => 'Save Entry';

  @override
  String get trajectoryLabel => 'TRAJECTORY';

  @override
  String get moodSavedToast => 'Mood recorded';

  @override
  String get retry => 'Retry';

  @override
  String get emptyHabitsTitle => 'No rituals yet';

  @override
  String get emptyHabitsSubtitle =>
      'Start with one small daily habit you can keep effortlessly.';

  @override
  String get emptyMoodTitle => 'No mood entries yet';

  @override
  String get emptyMoodSubtitle =>
      'Log how you feel to uncover gentle patterns over time.';

  @override
  String get switchThemeTooltip => 'Switch theme';
}
