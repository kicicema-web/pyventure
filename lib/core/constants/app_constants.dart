class AppConstants {
  AppConstants._();

  static const String appName = 'PyVenture';
  static const String appTagline = 'Learn Python. Defeat Bugs. Save the Realm.';
  static const String playerRole = 'Scriptomancer';

  // XP thresholds
  static const int xpPerLesson = 50;
  static const int xpBonusStreak = 25;
  static const int xpBossBonus = 200;

  // Animation durations
  static const Duration shortAnim = Duration(milliseconds: 200);
  static const Duration medAnim = Duration(milliseconds: 400);
  static const Duration longAnim = Duration(milliseconds: 800);
}
