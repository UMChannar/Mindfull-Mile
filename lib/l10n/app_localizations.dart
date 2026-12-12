import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindfull Mile'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navHabits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get navHabits;

  /// No description provided for @navBreathe.
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get navBreathe;

  /// No description provided for @navListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get navListen;

  /// No description provided for @navMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get navMood;

  /// No description provided for @onboardingBrand.
  ///
  /// In en, this message translates to:
  /// **'MINDFULL MILE'**
  String get onboardingBrand;

  /// No description provided for @onboardingHeadline.
  ///
  /// In en, this message translates to:
  /// **'A quieter way\nto move through\nyour day.'**
  String get onboardingHeadline;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily rituals, paced breathing, mood reflections, and calm audio — stored privately on your device.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get onboardingBegin;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get onboardingSkip;

  /// No description provided for @onboardingIntentionEyebrow.
  ///
  /// In en, this message translates to:
  /// **'02 / INTENTION'**
  String get onboardingIntentionEyebrow;

  /// No description provided for @onboardingIntentionTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like\nmore of?'**
  String get onboardingIntentionTitle;

  /// No description provided for @onboardingCadenceEyebrow.
  ///
  /// In en, this message translates to:
  /// **'03 / CADENCE'**
  String get onboardingCadenceEyebrow;

  /// No description provided for @onboardingCadenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Your starter routine\nis ready.'**
  String get onboardingCadenceTitle;

  /// No description provided for @onboardingDailyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get onboardingDailyCheckIn;

  /// No description provided for @onboardingIncludedRituals.
  ///
  /// In en, this message translates to:
  /// **'INCLUDED RITUALS'**
  String get onboardingIncludedRituals;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter Mindfull Mile'**
  String get onboardingEnter;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,\n{name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon,\n{name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening,\n{name}'**
  String greetingEvening(String name);

  /// No description provided for @todaysPace.
  ///
  /// In en, this message translates to:
  /// **'TODAY\'S PACE'**
  String get todaysPace;

  /// No description provided for @ritualsCompleteCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} rituals complete'**
  String ritualsCompleteCount(int done, int total);

  /// No description provided for @mindfulMinutesLogged.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mindful minutes logged'**
  String mindfulMinutesLogged(int minutes);

  /// No description provided for @checkInLabel.
  ///
  /// In en, this message translates to:
  /// **'CHECK-IN'**
  String get checkInLabel;

  /// No description provided for @checkInPrompt.
  ///
  /// In en, this message translates to:
  /// **'How do you feel?'**
  String get checkInPrompt;

  /// No description provided for @checkInRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded'**
  String get checkInRecorded;

  /// No description provided for @ritualsLabel.
  ///
  /// In en, this message translates to:
  /// **'RITUALS'**
  String get ritualsLabel;

  /// No description provided for @tapRowForDetail.
  ///
  /// In en, this message translates to:
  /// **'Tap row for history'**
  String get tapRowForDetail;

  /// No description provided for @recommendedAudio.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED AUDIO'**
  String get recommendedAudio;

  /// No description provided for @dailyAffirmation.
  ///
  /// In en, this message translates to:
  /// **'“Quiet the mind, and the soul will speak.”'**
  String get dailyAffirmation;

  /// No description provided for @consistencyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CONSISTENCY'**
  String get consistencyEyebrow;

  /// No description provided for @dailyRitualsTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Rituals'**
  String get dailyRitualsTitle;

  /// No description provided for @newHabitButton.
  ///
  /// In en, this message translates to:
  /// **'+ New'**
  String get newHabitButton;

  /// No description provided for @createHabitTitle.
  ///
  /// In en, this message translates to:
  /// **'New Ritual'**
  String get createHabitTitle;

  /// No description provided for @habitNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Ritual name'**
  String get habitNameLabel;

  /// No description provided for @habitNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Evening Journal'**
  String get habitNameHint;

  /// No description provided for @habitTypeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get habitTypeCheck;

  /// No description provided for @habitTypeCount.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get habitTypeCount;

  /// No description provided for @habitTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily target'**
  String get habitTargetLabel;

  /// No description provided for @habitUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get habitUnitLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @ritualHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'RITUAL HISTORY'**
  String get ritualHistoryTitle;

  /// No description provided for @currentStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'CURRENT'**
  String get currentStreakLabel;

  /// No description provided for @bestStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get bestStreakLabel;

  /// No description provided for @thirtyDayLabel.
  ///
  /// In en, this message translates to:
  /// **'30-DAY'**
  String get thirtyDayLabel;

  /// No description provided for @twelveWeekHeatmap.
  ///
  /// In en, this message translates to:
  /// **'12-WEEK HEATMAP'**
  String get twelveWeekHeatmap;

  /// No description provided for @pacedBreathEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PACED BREATH'**
  String get pacedBreathEyebrow;

  /// No description provided for @breathPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get breathPause;

  /// No description provided for @breathResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get breathResume;

  /// No description provided for @breathStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get breathStart;

  /// No description provided for @breathReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get breathReset;

  /// No description provided for @breathSessionSaved.
  ///
  /// In en, this message translates to:
  /// **'Breathing session logged (+{minutes} min)'**
  String breathSessionSaved(int minutes);

  /// No description provided for @audioLibraryEyebrow.
  ///
  /// In en, this message translates to:
  /// **'AUDIO LIBRARY'**
  String get audioLibraryEyebrow;

  /// No description provided for @guidedSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided Sessions'**
  String get guidedSessionsTitle;

  /// No description provided for @ambientMixLabel.
  ///
  /// In en, this message translates to:
  /// **'AMBIENT MIX'**
  String get ambientMixLabel;

  /// No description provided for @reflectionEyebrow.
  ///
  /// In en, this message translates to:
  /// **'REFLECTION'**
  String get reflectionEyebrow;

  /// No description provided for @moodAndPatternsTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood & Patterns'**
  String get moodAndPatternsTitle;

  /// No description provided for @saveEntryButton.
  ///
  /// In en, this message translates to:
  /// **'Save Entry'**
  String get saveEntryButton;

  /// No description provided for @trajectoryLabel.
  ///
  /// In en, this message translates to:
  /// **'TRAJECTORY'**
  String get trajectoryLabel;

  /// No description provided for @moodSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Mood recorded'**
  String get moodSavedToast;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @emptyHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'No rituals yet'**
  String get emptyHabitsTitle;

  /// No description provided for @emptyHabitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with one small daily habit you can keep effortlessly.'**
  String get emptyHabitsSubtitle;

  /// No description provided for @emptyMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'No mood entries yet'**
  String get emptyMoodTitle;

  /// No description provided for @emptyMoodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log how you feel to uncover gentle patterns over time.'**
  String get emptyMoodSubtitle;

  /// No description provided for @switchThemeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch theme'**
  String get switchThemeTooltip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
