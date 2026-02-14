import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/models/lesson.dart';

class ChapterScreen extends ConsumerWidget {
  const ChapterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapters = ref.watch(chaptersProvider);
    final player = ref.watch(playerProvider);

    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        itemCount: chapters.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 20),
              child: Text(
                'Lessons',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textH,
                  letterSpacing: -0.3,
                ),
              ),
            );
          }
          final ch = chapters[index - 1];
          final done = ch.lessons
              .where((l) => player.completedLessons.contains(l.id))
              .length;
          final locked = index > 1 &&
              !chapters[index - 2]
                  .lessons
                  .every((l) => player.completedLessons.contains(l.id));

          return _ChapterSection(
            chapter: ch,
            doneCount: done,
            locked: locked,
            completedIds: player.completedLessons,
          );
        },
      ),
    );
  }
}

class _ChapterSection extends StatelessWidget {
  final LessonChapter chapter;
  final int doneCount;
  final bool locked;
  final List<String> completedIds;

  const _ChapterSection({
    required this.chapter,
    required this.doneCount,
    required this.locked,
    required this.completedIds,
  });

  @override
  Widget build(BuildContext context) {
    final total = chapter.lessons.length;
    final allDone = doneCount == total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // chapter header
          Row(
            children: [
              Text(chapter.icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  chapter.title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: locked ? AppTheme.textM : AppTheme.textH,
                  ),
                ),
              ),
              if (locked)
                const Icon(Icons.lock_outline_rounded,
                    size: 16, color: AppTheme.textM),
              if (allDone)
                const Icon(Icons.check_circle_rounded,
                    size: 16, color: AppTheme.mint),
              if (!locked && !allDone)
                Text(
                  '$doneCount/$total',
                  style: const TextStyle(color: AppTheme.textM, fontSize: 12),
                ),
            ],
          ),
          if (!locked) ...[
            const SizedBox(height: 4),
            Text(
              chapter.subtitle,
              style: const TextStyle(color: AppTheme.textM, fontSize: 13),
            ),
            const SizedBox(height: 12),
            ...chapter.lessons.map((lesson) {
              final isDone = completedIds.contains(lesson.id);
              return _LessonRow(lesson: lesson, done: isDone);
            }),
          ],
          if (locked) ...[
            const SizedBox(height: 4),
            const Text(
              'Complete the previous chapter to unlock',
              style: TextStyle(color: AppTheme.textM, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  final Lesson lesson;
  final bool done;

  const _LessonRow({required this.lesson, required this.done});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push('/lesson/${lesson.id}'),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: done
                    ? AppTheme.mint.withOpacity(0.12)
                    : AppTheme.card,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                done ? Icons.check_rounded : Icons.code_rounded,
                size: 16,
                color: done ? AppTheme.mint : AppTheme.textM,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: TextStyle(
                      color: done ? AppTheme.textM : AppTheme.textH,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    '${lesson.xpReward} xp',
                    style: const TextStyle(color: AppTheme.textM, fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 18, color: AppTheme.textM),
          ],
        ),
      ),
    );
  }
}
