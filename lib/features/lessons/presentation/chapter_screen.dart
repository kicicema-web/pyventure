import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/core/widgets/glowing_card.dart';
import 'package:pyventure/models/lesson.dart';

class ChapterScreen extends ConsumerWidget {
  const ChapterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(chaptersProvider);
    final player = ref.watch(playerProvider);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Quest Log',
                style: GoogleFonts.orbitron(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryCyan,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final chapter = chapters[index];
                  final completedInChapter = chapter.lessons
                      .where((l) => player.completedLessons.contains(l.id))
                      .length;
                  final isUnlocked = _isChapterUnlocked(index, chapters, player);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _ChapterCard(
                      chapter: chapter,
                      completedCount: completedInChapter,
                      isUnlocked: isUnlocked,
                      completedLessons: player.completedLessons,
                    ),
                  );
                },
                childCount: chapters.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isChapterUnlocked(
    int index,
    List<LessonChapter> chapters,
    player,
  ) {
    if (index == 0) return true;
    final prevChapter = chapters[index - 1];
    return prevChapter.lessons
        .every((l) => player.completedLessons.contains(l.id));
  }
}

class _ChapterCard extends StatelessWidget {
  final LessonChapter chapter;
  final int completedCount;
  final bool isUnlocked;
  final List<String> completedLessons;

  const _ChapterCard({
    required this.chapter,
    required this.completedCount,
    required this.isUnlocked,
    required this.completedLessons,
  });

  @override
  Widget build(BuildContext context) {
    final total = chapter.lessons.length;
    final allDone = completedCount == total;

    return GlowingCard(
      glowColor: allDone
          ? AppTheme.accentGreen
          : isUnlocked
              ? AppTheme.primaryCyan
              : AppTheme.textSecondary.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(chapter.icon, style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapter.title,
                      style: GoogleFonts.orbitron(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    Text(
                      chapter.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              if (!isUnlocked)
                const Icon(Icons.lock, color: AppTheme.textSecondary, size: 20),
              if (allDone)
                const Icon(Icons.check_circle,
                    color: AppTheme.accentGreen, size: 20),
            ],
          ),
          if (isUnlocked) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: total > 0 ? completedCount / total : 0,
                backgroundColor: AppTheme.darkBg,
                color: allDone ? AppTheme.accentGreen : AppTheme.primaryCyan,
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$completedCount / $total Lessons',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 12),
            ...chapter.lessons.map((lesson) => _LessonTile(
                  lesson: lesson,
                  isCompleted: completedLessons.contains(lesson.id),
                )),
          ],
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  final Lesson lesson;
  final bool isCompleted;

  const _LessonTile({required this.lesson, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
        color: isCompleted ? AppTheme.accentGreen : AppTheme.textSecondary,
        size: 20,
      ),
      title: Text(
        lesson.title,
        style: TextStyle(
          color: isCompleted ? AppTheme.textSecondary : AppTheme.textPrimary,
          decoration: isCompleted ? TextDecoration.lineThrough : null,
          fontSize: 14,
        ),
      ),
      subtitle: Text(
        '${lesson.difficulty.emoji} ${lesson.difficulty.label} · ${lesson.xpReward} XP',
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppTheme.textSecondary,
        size: 20,
      ),
      onTap: () => context.push('/lesson/${lesson.id}'),
    );
  }
}
