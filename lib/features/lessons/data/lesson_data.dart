import 'package:pyventure/models/lesson.dart';

class LessonData {
  static const List<LessonChapter> chapters = [
    LessonChapter(
      id: 'ch1',
      title: 'Chapter 1: Awakening',
      subtitle: 'The Basics of Python',
      icon: '🌟',
      lessons: [
        Lesson(
          id: 'ch1_01',
          title: 'Hello, World!',
          description: 'Your first spell - printing text to the console',
          story:
              'You awaken in a corrupted digital realm. A flickering terminal appears before you. '
              'To prove you are the chosen Scriptomancer, you must speak your first words of power...',
          concept: 'The print() function outputs text to the console. '
              'Text must be wrapped in quotes (single or double).',
          instructions:
              'Write a spell that prints "Hello, World!" to the console.',
          starterCode: '# Cast your first spell!\n# Use print() to say hello\n',
          expectedOutput: 'Hello, World!',
          hint: 'Use print("Hello, World!")',
          xpReward: 50,
          difficulty: LessonDifficulty.novice,
        ),
        Lesson(
          id: 'ch1_02',
          title: 'Mana Containers',
          description: 'Store values in variables',
          story:
              'The realm needs containers to hold its magical energy. '
              'Variables are like enchanted bottles - each one holds a value you name.',
          concept: 'Variables store data. Use = to assign a value. '
              'Python figures out the type automatically.',
          instructions:
              'Create a variable called "mana" with value 100, then print it.',
          starterCode:
              '# Create a mana container\n# mana = ???\n# Print the mana value\n',
          expectedOutput: '100',
          hint: 'mana = 100\nprint(mana)',
          xpReward: 60,
          difficulty: LessonDifficulty.novice,
        ),
        Lesson(
          id: 'ch1_03',
          title: 'Types of Magic',
          description: 'Understanding data types',
          story:
              'Not all magic is the same. Numbers fuel strength spells, '
              'text weaves communication enchantments, and booleans control fate itself.',
          concept: 'Python has types: int (whole numbers), float (decimals), '
              'str (text), bool (True/False). Use type() to check.',
          instructions:
              'Create variables: health=100, name="Scriptomancer", alive=True. '
              'Print the type of each.',
          starterCode:
              '# Define three types of magic\nhealth = 100\nname = "Scriptomancer"\nalive = True\n\n# Print their types\n',
          expectedOutput:
              "<class 'int'>\n<class 'str'>\n<class 'bool'>",
          hint:
              'print(type(health))\nprint(type(name))\nprint(type(alive))',
          xpReward: 70,
          difficulty: LessonDifficulty.novice,
        ),
        Lesson(
          id: 'ch1_04',
          title: 'Arithmetic Incantations',
          description: 'Math operations in Python',
          story:
              'To calculate damage and healing, a Scriptomancer must master '
              'the ancient arithmetic incantations: +, -, *, /, and the mighty **.',
          concept: 'Python supports: + - * / (division), // (floor division), '
              '% (modulo), ** (power).',
          instructions:
              'Calculate: A wizard with 50 base_damage and a 2x multiplier. '
              'Print the total damage.',
          starterCode:
              'base_damage = 50\nmultiplier = 2\n\n# Calculate total damage\n# total = ???\n# Print it\n',
          expectedOutput: '100',
          hint: 'total = base_damage * multiplier\nprint(total)',
          xpReward: 60,
          difficulty: LessonDifficulty.novice,
        ),
        Lesson(
          id: 'ch1_05',
          title: 'String Sorcery',
          description: 'Manipulating text with string operations',
          story:
              'Words have power in this realm. Learn to combine, repeat, '
              'and transform strings to craft powerful incantations.',
          concept:
              'Strings can be concatenated (+), repeated (*), '
              'and formatted with f-strings: f"Hello {name}".',
          instructions:
              'Create title="Scriptomancer" and level=1. '
              'Print "Scriptomancer - Level 1" using an f-string.',
          starterCode:
              'title = "Scriptomancer"\nlevel = 1\n\n# Use an f-string to combine them\n',
          expectedOutput: 'Scriptomancer - Level 1',
          hint: 'print(f"{title} - Level {level}")',
          xpReward: 70,
          difficulty: LessonDifficulty.novice,
        ),
      ],
    ),
    LessonChapter(
      id: 'ch2',
      title: 'Chapter 2: The Branching Paths',
      subtitle: 'Control Flow & Decisions',
      icon: '🔮',
      lessons: [
        Lesson(
          id: 'ch2_01',
          title: 'The If Gate',
          description: 'Making decisions with if statements',
          story:
              'You reach a fork in the corrupted path. A magical gate blocks your way. '
              'Only those who can evaluate truth may pass.',
          concept:
              'if condition: runs code when True. '
              'else: runs when False. elif: checks another condition.',
          instructions:
              'Check if health > 0. If so, print "Alive". Otherwise print "Defeated".',
          starterCode: 'health = 75\n\n# Check if the hero is alive\n',
          expectedOutput: 'Alive',
          hint: 'if health > 0:\n    print("Alive")\nelse:\n    print("Defeated")',
          xpReward: 80,
          difficulty: LessonDifficulty.apprentice,
        ),
        Lesson(
          id: 'ch2_02',
          title: 'Comparison Runes',
          description: 'Using comparison operators',
          story:
              'Ancient runes are carved into the dungeon walls. '
              'Each one represents a comparison: equal, not equal, greater, lesser...',
          concept:
              'Comparison operators: == != > < >= <= '
              'They return True or False.',
          instructions:
              'Given score=85, check: is it >= 90 ("S Rank"), >= 70 ("A Rank"), '
              'or else ("B Rank"). Print the rank.',
          starterCode: 'score = 85\n\n# Determine the rank\n',
          expectedOutput: 'A Rank',
          hint:
              'if score >= 90:\n    print("S Rank")\nelif score >= 70:\n    print("A Rank")\nelse:\n    print("B Rank")',
          xpReward: 80,
          difficulty: LessonDifficulty.apprentice,
        ),
        Lesson(
          id: 'ch2_03',
          title: 'Logic Chains',
          description: 'Combining conditions with and/or/not',
          story:
              'Some doors require multiple keys. You must combine '
              'conditions using the logical chains: and, or, not.',
          concept:
              'and: both must be True. or: at least one True. '
              'not: flips True/False.',
          instructions:
              'Check if has_key=True AND level >= 5. '
              'If both, print "Door opens". Otherwise "Locked".',
          starterCode: 'has_key = True\nlevel = 7\n\n# Can you open the door?\n',
          expectedOutput: 'Door opens',
          hint:
              'if has_key and level >= 5:\n    print("Door opens")\nelse:\n    print("Locked")',
          xpReward: 90,
          difficulty: LessonDifficulty.apprentice,
        ),
      ],
    ),
    LessonChapter(
      id: 'ch3',
      title: 'Chapter 3: Time Spells',
      subtitle: 'Loops & Iteration',
      icon: '⏳',
      lessons: [
        Lesson(
          id: 'ch3_01',
          title: 'The For Loop Ritual',
          description: 'Repeating actions with for loops',
          story:
              'A ritual requires you to chant a spell exactly 5 times. '
              'The for loop lets you repeat actions a precise number of times.',
          concept:
              'for i in range(n): repeats n times. '
              'range(5) gives 0,1,2,3,4.',
          instructions: 'Use a for loop to print "Casting..." 5 times.',
          starterCode: '# Chant the spell 5 times\n',
          expectedOutput:
              'Casting...\nCasting...\nCasting...\nCasting...\nCasting...',
          hint: 'for i in range(5):\n    print("Casting...")',
          xpReward: 80,
          difficulty: LessonDifficulty.apprentice,
        ),
        Lesson(
          id: 'ch3_02',
          title: 'While Loop Enchantment',
          description: 'Looping while a condition is true',
          story:
              'An enemy has 3 hit points. Keep attacking until it falls! '
              'The while loop continues as long as its condition is true.',
          concept:
              'while condition: repeats while True. '
              'Make sure the condition eventually becomes False!',
          instructions:
              'Start with enemy_hp=3. While > 0, subtract 1 and print the hp.',
          starterCode: 'enemy_hp = 3\n\n# Attack until defeated\n',
          expectedOutput: '2\n1\n0',
          hint:
              'while enemy_hp > 0:\n    enemy_hp -= 1\n    print(enemy_hp)',
          xpReward: 90,
          difficulty: LessonDifficulty.apprentice,
        ),
        Lesson(
          id: 'ch3_03',
          title: 'List Traversal',
          description: 'Iterating over collections',
          story:
              'Your inventory is full of potions. You must inspect each one '
              'to find which are useful for the battle ahead.',
          concept:
              'Lists store multiple items: [a, b, c]. '
              'Use for item in list: to visit each element.',
          instructions:
              'Create a list of spells ["Fire", "Ice", "Thunder"]. '
              'Print each spell.',
          starterCode: 'spells = ["Fire", "Ice", "Thunder"]\n\n# Print each spell\n',
          expectedOutput: 'Fire\nIce\nThunder',
          hint: 'for spell in spells:\n    print(spell)',
          xpReward: 80,
          difficulty: LessonDifficulty.apprentice,
        ),
      ],
    ),
    LessonChapter(
      id: 'ch4',
      title: 'Chapter 4: Reusable Incantations',
      subtitle: 'Functions & Modularity',
      icon: '📜',
      lessons: [
        Lesson(
          id: 'ch4_01',
          title: 'Defining Functions',
          description: 'Create reusable blocks of code',
          story:
              'A wise elder teaches you to bottle your spells into scrolls. '
              'Functions let you write code once and reuse it forever.',
          concept:
              'def function_name(params): defines a function. '
              'return sends a value back. Call with function_name().',
          instructions:
              'Define a function greet(name) that returns "Hello, {name}!". '
              'Print greet("World").',
          starterCode: '# Define the greet function\n\n# Call it\n',
          expectedOutput: 'Hello, World!',
          hint:
              'def greet(name):\n    return f"Hello, {name}!"\n\nprint(greet("World"))',
          xpReward: 100,
          difficulty: LessonDifficulty.wizard,
        ),
        Lesson(
          id: 'ch4_02',
          title: 'Parameters & Returns',
          description: 'Passing data in and out of functions',
          story:
              'Your damage spell needs to know the base power and the multiplier. '
              'Parameters feed data into your incantation.',
          concept:
              'Functions can take multiple parameters and return results. '
              'Default values: def f(x, y=1).',
          instructions:
              'Create calculate_damage(base, multiplier=2) that returns base * multiplier. '
              'Print calculate_damage(25) and calculate_damage(25, 3).',
          starterCode: '# Create the damage calculator\n\n# Test it\n',
          expectedOutput: '50\n75',
          hint:
              'def calculate_damage(base, multiplier=2):\n    return base * multiplier\n\nprint(calculate_damage(25))\nprint(calculate_damage(25, 3))',
          xpReward: 100,
          difficulty: LessonDifficulty.wizard,
        ),
      ],
    ),
    LessonChapter(
      id: 'ch5',
      title: 'Chapter 5: Data Structures',
      subtitle: 'Lists, Dicts & More',
      icon: '🗃️',
      lessons: [
        Lesson(
          id: 'ch5_01',
          title: 'Dictionaries of Power',
          description: 'Key-value storage with dictionaries',
          story:
              'The ancient library holds a registry of every monster. '
              'Each entry maps a name to its stats - this is a dictionary.',
          concept:
              'dict = {"key": value}. Access with dict["key"]. '
              'Add with dict["new_key"] = value.',
          instructions:
              'Create a dict monster with "name": "Goblin", "hp": 30, "attack": 5. '
              'Print each value.',
          starterCode: '# Create the monster registry\n\n# Print its stats\n',
          expectedOutput: 'Goblin\n30\n5',
          hint:
              'monster = {"name": "Goblin", "hp": 30, "attack": 5}\nprint(monster["name"])\nprint(monster["hp"])\nprint(monster["attack"])',
          xpReward: 100,
          difficulty: LessonDifficulty.wizard,
        ),
      ],
    ),
  ];

  static Lesson? getLessonById(String id) {
    for (final chapter in chapters) {
      for (final lesson in chapter.lessons) {
        if (lesson.id == id) return lesson;
      }
    }
    return null;
  }

  static LessonChapter? getChapterById(String id) {
    for (final chapter in chapters) {
      if (chapter.id == id) return chapter;
    }
    return null;
  }

  static int get totalLessons =>
      chapters.fold(0, (sum, ch) => sum + ch.lessons.length);
}
