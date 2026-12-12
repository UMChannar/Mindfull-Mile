abstract final class Routes {
  static const String onboarding = '/onboarding';
  static const String today = '/today';
  static const String habits = '/habits';
  static const String habitDetail = '/habits/:habitId';
  static const String breathing = '/breathing';
  static const String meditate = '/meditate';
  static const String player = '/meditate/:sessionId';
  static const String mood = '/mood';

  static String habitDetailPath(String id) => '/habits/$id';
  static String playerPath(String id) => '/meditate/$id';
}
