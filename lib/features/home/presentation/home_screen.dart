import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
    final completedIds = ref.watch(completedLessonIdsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          // greeting
          Text(
            'Hey, ${player.name}',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.textH,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            player.rank,
            style: const TextStyle(color: AppTheme.textM, fontSize: 14),
          ),

          const SizedBox(height: 24),

          // xp card
          AppCard(
            child: XpBar(
              progress: player.levelProgress,
              currentXp: player.xp,
              maxXp: player.xpForNextLevel,
              level: player.level,
            ),
          ),

          const SizedBox(height: 14),

          // streak + progress row
          Row(
            children: [
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🔥',
                        style: TextStyle(fontSize: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${player.currentStreak}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textH,
                        ),
                      ),
                      const Text(
                        'day streak',
                        style: TextStyle(color: AppTheme.textM, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('📚', style: TextStyle(fontSize: 22)),
                      const SizedBox(height: 8),
                      Text(
                        '${player.completedLessons.length}/${LessonData.totalLessons}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textH,
                        ),
                      ),
                      const Text(
                        'lessons done',
                        style: TextStyle(color: AppTheme.textM, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // continue / sandbox buttons
          _buildAction(
            context,
            icon: Icons.arrow_forward_rounded,
            label: 'Continue learning',
            sub: _nextLessonName(completedIds),
            color: AppTheme.accent,
            onTap: () => context.go('/chapters'),
          ),
          const SizedBox(height: 10),
          _buildAction(
            context,
            icon: Icons.terminal_rounded,
            label: 'Sandbox',
            sub: 'Write whatever you want',
            color: AppTheme.warm,
            onTap: () => context.push('/code-runner'),
          ),

          const SizedBox(height: 28),

          // tip
          const Text(
            'TIP OF THE DAY',
            style: TextStyle(
              color: AppTheme.textM,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _dailyTip(),
            style: const TextStyle(
              color: AppTheme.textB,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String sub,
    required Color color,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppTheme.textH,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  sub,
                  style: const TextStyle(color: AppTheme.textM, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppTheme.textM, size: 20),
        ],
      ),
    );
  }

  String _nextLessonName(Set<String> completed) {
    for (final ch in LessonData.chapters) {
      for (final l in ch.lessons) {
        if (!completed.contains(l.id)) return l.title;
      }
    }
    return 'All done!';
  }

  String _dailyTip() {
    const tips = [
      'Python uses indentation instead of braces for code blocks. Tabs or spaces — pick one and stick with it.',
      'len() works on strings, lists, dicts, and most collections.',
      'Everything in Python is an object. Even numbers have methods.',
      'Use # for comments. Future-you will thank present-you.',
      'f-strings are the cleanest way to format text: f"Hello {name}"',
      'You can swap variables in one line: a, b = b, a',
      'range(5) gives you 0 through 4, not 1 through 5.',
    ];
    return tips[DateTime.now().day % tips.length];
  }
}
