import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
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

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Avatar
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryCyan, AppTheme.primaryPurple],
                ),
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: AppTheme.darkCard,
                child: const Icon(
                  Icons.auto_fix_high,
                  size: 40,
                  color: AppTheme.primaryCyan,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              player.name,
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryCyan,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.primaryPurple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                player.rank,
                style: const TextStyle(
                  color: AppTheme.primaryPurple,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // XP bar
            GlowingCard(
              child: XpBar(
                progress: player.levelProgress,
                currentXp: player.xp,
                maxXp: player.xpForNextLevel,
                level: player.level,
              ),
            ),
            const SizedBox(height: 16),

            // Stats grid
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department,
                    value: '${player.currentStreak}',
                    label: 'Day Streak',
                    color: AppTheme.accentGold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle_outline,
                    value: '${player.completedLessons.length}',
                    label: 'Quests Done',
                    color: AppTheme.accentGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.code,
                    value: '${player.totalLinesWritten}',
                    label: 'Lines Written',
                    color: AppTheme.primaryCyan,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.emoji_events,
                    value: '${player.longestStreak}',
                    label: 'Best Streak',
                    color: AppTheme.primaryPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Achievements
            GlowingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Achievements',
                    style: GoogleFonts.orbitron(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryCyan,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _AchievementTile(
                    icon: '🌟',
                    title: 'First Spell',
                    desc: 'Complete your first lesson',
                    unlocked: player.completedLessons.isNotEmpty,
                  ),
                  _AchievementTile(
                    icon: '🔥',
                    title: 'On Fire',
                    desc: '3-day streak',
                    unlocked: player.longestStreak >= 3,
                  ),
                  _AchievementTile(
                    icon: '⚡',
                    title: 'Chapter Master',
                    desc: 'Complete Chapter 1',
                    unlocked: LessonData.chapters.first.lessons
                        .every((l) => player.completedLessons.contains(l.id)),
                  ),
                  _AchievementTile(
                    icon: '🧙',
                    title: 'Wizard Rank',
                    desc: 'Reach Level 10',
                    unlocked: player.level >= 10,
                  ),
                  _AchievementTile(
                    icon: '👑',
                    title: 'Grand Scriptomancer',
                    desc: 'Complete all quests',
                    unlocked: player.completedLessons.length >=
                        LessonData.totalLessons,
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

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlowingCard(
      glowColor: color,
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.orbitron(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final String icon;
  final String title;
  final String desc;
  final bool unlocked;

  const _AchievementTile({
    required this.icon,
    required this.title,
    required this.desc,
    required this.unlocked,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(
            icon,
            style: TextStyle(
              fontSize: 24,
              color: unlocked ? null : Colors.grey,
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
                    color: unlocked
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  desc,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          if (unlocked)
            const Icon(Icons.check_circle,
                color: AppTheme.accentGreen, size: 20)
          else
            const Icon(Icons.lock_outline,
                color: AppTheme.textSecondary, size: 20),
        ],
      ),
    );
  }
}
