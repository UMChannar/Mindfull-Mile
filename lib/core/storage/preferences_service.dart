import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PreferencesService {
  bool get onboardingSeen;
  Future<void> setOnboardingSeen(bool value);

  String get userName;
  Future<void> setUserName(String value);

  String get reminderTime;
  Future<void> setReminderTime(String value);

  List<String> get selectedGoals;
  Future<void> setSelectedGoals(List<String> goals);

  ThemeMode get themeMode;
  Future<void> setThemeMode(ThemeMode mode);

  bool get demoSeeded;
  Future<void> setDemoSeeded(bool value);
}

final class SharedPreferencesService implements PreferencesService {
  SharedPreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const String _kOnboardingSeen = 'onboarding_seen';
  static const String _kUserName = 'user_name';
  static const String _kReminderTime = 'reminder_time';
  static const String _kSelectedGoals = 'selected_goals';
  static const String _kThemeMode = 'theme_mode';
  static const String _kDemoSeeded = 'demo_seeded';

  @override
  bool get onboardingSeen => _prefs.getBool(_kOnboardingSeen) ?? false;

  @override
  Future<void> setOnboardingSeen(bool value) =>
      _prefs.setBool(_kOnboardingSeen, value);

  @override
  String get userName => _prefs.getString(_kUserName) ?? 'Lukas';

  @override
  Future<void> setUserName(String value) => _prefs.setString(_kUserName, value);

  @override
  String get reminderTime => _prefs.getString(_kReminderTime) ?? '08:00';

  @override
  Future<void> setReminderTime(String value) =>
      _prefs.setString(_kReminderTime, value);

  @override
  List<String> get selectedGoals =>
      _prefs.getStringList(_kSelectedGoals) ??
      const ['Stillness', 'Daily Rituals'];

  @override
  Future<void> setSelectedGoals(List<String> goals) =>
      _prefs.setStringList(_kSelectedGoals, goals);

  @override
  ThemeMode get themeMode {
    final raw = _prefs.getString(_kThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(_kThemeMode, mode.name);

  @override
  bool get demoSeeded => _prefs.getBool(_kDemoSeeded) ?? false;

  @override
  Future<void> setDemoSeeded(bool value) => _prefs.setBool(_kDemoSeeded, value);
}
