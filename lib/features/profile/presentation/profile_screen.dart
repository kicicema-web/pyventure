import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/core/widgets/glowing_card.dart';
import 'package:pyventure/core/widgets/xp_bar.dart';
import 'package:pyventure/features/lessons/data/lesson_data.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final completedIds = ref.watch(completedLessonIdsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        children: [
          // name + rank
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.person_rounded,
                    color: AppTheme.accent, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textH,
                    ),
                  ),
                  Text(
                    player.rank,
                    style: const TextStyle(color: AppTheme.textM, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // xp
          AppCard(
            child: XpBar(
              progress: player.levelProgress,
              currentXp: player.xp,
              maxXp: player.xpForNextLevel,
              level: player.level,
            ),
          ),

          const SizedBox(height: 24),

          // stats
          const Text(
            'STATS',
            style: TextStyle(
              color: AppTheme.textM,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          _statRow('Current streak', '${player.currentStreak} days'),
          _statRow('Longest streak', '${player.longestStreak} days'),
          _statRow('Lessons completed', '${completedIds.length}'),
          _statRow('Lines written', '${player.totalLinesWritten}'),

          const SizedBox(height: 28),

          // achievements
          const Text(
            'ACHIEVEMENTS',
            style: TextStyle(
              color: AppTheme.textM,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          _badge(
            'First Spell',
            'Complete your first lesson',
            completedIds.isNotEmpty,
          ),
          _badge(
            'On Fire',
            'Reach a 3-day streak',
            player.longestStreak >= 3,
          ),
          _badge(
            'Chapter 1 Done',
            'Complete all of Chapter 1',
            LessonData.chapters.first.lessons
                .every((l) => completedIds.contains(l.id)),
          ),
          _badge(
            'Level 10',
            'Reach level 10',
            player.level >= 10,
          ),
          _badge(
            'Completionist',
            'Finish every lesson',
            completedIds.length >= LessonData.totalLessons,
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textB, fontSize: 14)),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textH,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String title, String desc, bool unlocked) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: unlocked
                    ? AppTheme.mint.withOpacity(0.12)
                    : AppTheme.ink,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                unlocked ? Icons.check_rounded : Icons.lock_outline_rounded,
                size: 16,
                color: unlocked ? AppTheme.mint : AppTheme.textM,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: unlocked ? AppTheme.textH : AppTheme.textM,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    desc,
                    style: const TextStyle(color: AppTheme.textM, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
