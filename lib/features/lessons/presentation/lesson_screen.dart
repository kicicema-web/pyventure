import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/services/python_simulator.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/core/widgets/glowing_card.dart';
import 'package:pyventure/features/code_runner/presentation/code_editor_widget.dart';
import 'package:pyventure/features/lessons/data/lesson_data.dart';
import 'package:pyventure/models/lesson.dart';

/// Cached monospace styles — built once.
final _monoStyle = GoogleFonts.jetBrainsMono(
  color: AppTheme.textH,
  fontSize: 13,
  height: 1.5,
);
final _hintStyle = GoogleFonts.jetBrainsMono(
  color: AppTheme.gold,
  fontSize: 12,
  height: 1.6,
);

class LessonScreen extends ConsumerStatefulWidget {
  final String lessonId;
  const LessonScreen({super.key, required this.lessonId});

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  late final Lesson? _lesson;
  late final TextEditingController _codeController;
  String _output = '';
  bool _isCorrect = false;
  bool _showHint = false;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _lesson = LessonData.getLessonById(widget.lessonId);
    _codeController = TextEditingController(text: _lesson?.starterCode ?? '');
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _runCode() async {
    setState(() => _isRunning = true);

    // Run Python simulation off the main thread.
    final output = await simulatePythonAsync(_codeController.text);

    if (!mounted) return;
    final correct = output.trim() == (_lesson?.expectedOutput.trim() ?? '');

    setState(() {
      _output = output;
      _isRunning = false;
      _isCorrect = correct;
    });

    if (correct) {
      ref.read(playerProvider.notifier).completeLesson(
            widget.lessonId,
            _lesson?.xpReward ?? 50,
          );
      _showSuccess();
    }
  }

  void _showSuccess() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.mint.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.check_rounded,
                  size: 28, color: AppTheme.mint),
            ),
            const SizedBox(height: 16),
            const Text(
              'Nice work!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textH,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '+${_lesson?.xpReward ?? 50} xp',
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.pop();
                },
                child: const Text('Continue'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_lesson == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Not Found')),
        body: const Center(child: Text('Lesson not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_lesson.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              children: [
                // story
                Text(
                  _lesson.story,
                  style: const TextStyle(
                    color: AppTheme.textB,
                    fontSize: 14,
                    height: 1.7,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 20),

                // concept
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Concept',
                        style: TextStyle(
                          color: AppTheme.textH,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _lesson.concept,
                        style: const TextStyle(
                          color: AppTheme.textB,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // task
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.accent.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.accent.withOpacity(0.15),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.flag_rounded,
                          size: 16, color: AppTheme.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _lesson.instructions,
                          style: const TextStyle(
                            color: AppTheme.textH,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // editor
                CodeEditorWidget(controller: _codeController),
                const SizedBox(height: 14),

                // output
                if (_output.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _isCorrect
                          ? AppTheme.mint.withOpacity(0.08)
                          : const Color(0xFF1B1B2F),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isCorrect
                            ? AppTheme.mint.withOpacity(0.2)
                            : AppTheme.card,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _isCorrect
                                  ? Icons.check_circle_rounded
                                  : Icons.terminal_rounded,
                              size: 14,
                              color: _isCorrect
                                  ? AppTheme.mint
                                  : AppTheme.textM,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isCorrect ? 'Correct!' : 'Output',
                              style: TextStyle(
                                color: _isCorrect
                                    ? AppTheme.mint
                                    : AppTheme.textM,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(_output, style: _monoStyle),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                // hint
                if (!_isCorrect)
                  GestureDetector(
                    onTap: () => setState(() => _showHint = !_showHint),
                    child: Text(
                      _showHint ? 'Hide hint' : 'Stuck? Show hint',
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                if (_showHint) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.gold.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(_lesson.hint, style: _hintStyle),
                  ),
                ],
              ],
            ),
          ),

          // run button
          Container(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              border: Border(top: BorderSide(color: AppTheme.card)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isRunning ? null : _runCode,
                  child: Text(_isRunning ? 'Running...' : 'Run'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
