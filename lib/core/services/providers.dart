import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyventure/core/services/hive_service.dart';
import 'package:pyventure/features/lessons/data/lesson_data.dart';
import 'package:pyventure/models/lesson.dart';
import 'package:pyventure/models/player.dart';

// Player provider
final playerProvider = StateNotifierProvider<PlayerNotifier, Player>((ref) {
  return PlayerNotifier(HiveService.getPlayer());
});

class PlayerNotifier extends StateNotifier<Player> {
  PlayerNotifier(super.player);

  void completeLesson(String lessonId, int xpReward) {
    if (!state.completedLessons.contains(lessonId)) {
      state.completedLessons.add(lessonId);
      state.addXp(xpReward);
      state.updateStreak();
      state = HiveService.getPlayer(); // Refresh state
    }
  }

  void updateName(String name) {
    state.name = name;
    state.save();
    state = HiveService.getPlayer();
  }

  void addLines(int count) {
    state.totalLinesWritten += count;
    state.save();
  }
}

// Chapters provider
final chaptersProvider = Provider<List<LessonChapter>>((ref) {
  return LessonData.chapters;
});

// Current lesson provider
final currentLessonProvider = StateProvider<Lesson?>((ref) => null);

// Code output provider
final codeOutputProvider = StateProvider<String>((ref) => '');

// Code running state
final isRunningCodeProvider = StateProvider<bool>((ref) => false);

// Onboarding state
final hasCompletedOnboardingProvider = Provider<bool>((ref) {
  return HiveService.hasCompletedOnboarding;
});

// Progress provider
final progressProvider = Provider<double>((ref) {
  final player = ref.watch(playerProvider);
  final total = LessonData.totalLessons;
  if (total == 0) return 0;
  return player.completedLessons.length / total;
});
