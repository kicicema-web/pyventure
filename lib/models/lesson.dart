class LessonChapter {
  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final List<Lesson> lessons;

  const LessonChapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.lessons,
  });
}

class Lesson {
  final String id;
  final String title;
  final String description;
  final String story;
  final String concept;
  final String instructions;
  final String starterCode;
  final String expectedOutput;
  final String hint;
  final int xpReward;
  final LessonDifficulty difficulty;

  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.story,
    required this.concept,
    required this.instructions,
    required this.starterCode,
    required this.expectedOutput,
    required this.hint,
    this.xpReward = 50,
    this.difficulty = LessonDifficulty.novice,
  });
}

enum LessonDifficulty {
  novice('Novice', '🌱'),
  apprentice('Apprentice', '⚔️'),
  wizard('Wizard', '🧙'),
  archmage('Archmage', '👑');

  final String label;
  final String emoji;
  const LessonDifficulty(this.label, this.emoji);
}
