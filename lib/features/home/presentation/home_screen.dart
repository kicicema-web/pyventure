import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/core/widgets/glowing_card.dart';
import 'package:pyventure/core/widgets/xp_bar.dart';
import 'package:pyventure/features/lessons/data/lesson_data.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final progress = ref.watch(progressProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, player.name),
            const SizedBox(height: 24),
            _buildPlayerCard(context, player),
            const SizedBox(height: 20),
            _buildStreakCard(context, player),
            const SizedBox(height: 20),
            _buildProgressCard(context, progress, player),
            const SizedBox(height: 20),
            _buildQuickActions(context),
            const SizedBox(height: 20),
            _buildDailyTip(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back,',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                name,
                style: GoogleFonts.orbitron(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryCyan,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.primaryCyan, width: 2),
            color: AppTheme.darkCard,
          ),
          child: const Icon(
            Icons.auto_fix_high,
            color: AppTheme.primaryCyan,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCard(BuildContext context, player) {
    return GlowingCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryPurple.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  player.rank,
                  style: const TextStyle(
                    color: AppTheme.primaryPurple,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${player.completedLessons.length} / ${LessonData.totalLessons} Quests',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          XpBar(
            progress: player.levelProgress,
            currentXp: player.xp,
            maxXp: player.xpForNextLevel,
            level: player.level,
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, player) {
    return GlowingCard(
      glowColor: AppTheme.accentGold,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accentGold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('🔥', style: TextStyle(fontSize: 28)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${player.currentStreak} Day Streak',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.accentGold,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Best: ${player.longestStreak} days',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, double progress, player) {
    final percent = (progress * 100).toInt();
    return GlowingCard(
      glowColor: AppTheme.accentGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quest Progress',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.darkBg,
              color: AppTheme.accentGreen,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$percent% Complete',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            icon: Icons.play_arrow_rounded,
            label: 'Continue Quest',
            color: AppTheme.primaryCyan,
            onTap: () => context.go('/chapters'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionButton(
            icon: Icons.terminal,
            label: 'Free Code',
            color: AppTheme.primaryPurple,
            onTap: () => context.push('/code-runner'),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyTip(BuildContext context) {
    const tips = [
      'Python uses indentation (spaces) instead of braces {} for code blocks.',
      'You can use len() to find the length of a string or list.',
      'In Python, everything is an object - even numbers and strings!',
      'Use # to write comments. They help others (and future you) understand code.',
      'f-strings (f"Hello {name}") are the modern way to format strings.',
    ];
    final tipIndex = DateTime.now().day % tips.length;

    return GlowingCard(
      glowColor: AppTheme.accentGold.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb_outline,
                  color: AppTheme.accentGold, size: 20),
              const SizedBox(width: 8),
              Text(
                'Daily Snippet',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.accentGold,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tips[tipIndex],
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GlowingCard(
      glowColor: color,
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
