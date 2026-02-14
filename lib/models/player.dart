import 'package:hive/hive.dart';

part 'player.g.dart';

@HiveType(typeId: 0)
class Player extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int xp;

  @HiveField(2)
  int level;

  @HiveField(3)
  int currentStreak;

  @HiveField(4)
  int longestStreak;

  @HiveField(5)
  List<String> completedLessons;

  @HiveField(6)
  DateTime? lastActiveDate;

  @HiveField(7)
  int totalLinesWritten;

  @HiveField(8)
  int totalTimeMinutes;

  @HiveField(9)
  String avatarId;

  @HiveField(10)
  List<String> unlockedBadges;

  Player({
    this.name = 'Scriptomancer',
    this.xp = 0,
    this.level = 1,
    this.currentStreak = 0,
    this.longestStreak = 0,
    List<String>? completedLessons,
    this.lastActiveDate,
    this.totalLinesWritten = 0,
    this.totalTimeMinutes = 0,
    this.avatarId = 'default',
    List<String>? unlockedBadges,
  })  : completedLessons = completedLessons ?? [],
        unlockedBadges = unlockedBadges ?? [];

  int get xpForNextLevel => level * 200;
  double get levelProgress => xp / xpForNextLevel;

  String get rank {
    if (level < 5) return 'Novice Coder';
    if (level < 10) return 'Apprentice Scripter';
    if (level < 20) return 'Code Wizard';
    if (level < 35) return 'Archmage';
    return 'Grand Scriptomancer';
  }

  void addXp(int amount) {
    xp += amount;
    while (xp >= xpForNextLevel) {
      xp -= xpForNextLevel;
      level++;
    }
    save();
  }

  void updateStreak() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastActiveDate == null) {
      currentStreak = 1;
    } else {
      final lastDate = DateTime(
        lastActiveDate!.year,
        lastActiveDate!.month,
        lastActiveDate!.day,
      );
      final diff = today.difference(lastDate).inDays;

      if (diff == 1) {
        currentStreak++;
      } else if (diff > 1) {
        currentStreak = 1;
      }
    }

    if (currentStreak > longestStreak) {
      longestStreak = currentStreak;
    }
    lastActiveDate = now;
    save();
  }
}
