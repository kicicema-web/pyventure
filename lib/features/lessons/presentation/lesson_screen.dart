import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/services/providers.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/core/widgets/glowing_card.dart';
import 'package:pyventure/features/code_runner/presentation/code_editor_widget.dart';
import 'package:pyventure/features/lessons/data/lesson_data.dart';
import 'package:pyventure/models/lesson.dart';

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

  void _runCode() {
    setState(() => _isRunning = true);

    // Simple Python output simulation for print statements
    final code = _codeController.text;
    final output = _simulatePython(code);

    setState(() {
      _output = output;
      _isRunning = false;
      _isCorrect = output.trim() == (_lesson?.expectedOutput.trim() ?? '');
    });

    if (_isCorrect) {
      ref.read(playerProvider.notifier).completeLesson(
            widget.lessonId,
            _lesson?.xpReward ?? 50,
          );
      _showSuccessDialog();
    }
  }

  String _simulatePython(String code) {
    // Basic Python print() simulator for offline use
    // This handles simple print statements, variables, and f-strings
    final lines = code.split('\n');
    final output = <String>[];
    final vars = <String, dynamic>{};

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      // Variable assignment
      final assignMatch = RegExp(r'^(\w+)\s*=\s*(.+)$').firstMatch(line);
      if (assignMatch != null && !line.startsWith('print')) {
        final name = assignMatch.group(1)!;
        final value = _evalExpression(assignMatch.group(2)!, vars);
        vars[name] = value;
        continue;
      }

      // Print statement
      final printMatch = RegExp(r'^print\((.+)\)$').firstMatch(line);
      if (printMatch != null) {
        final arg = printMatch.group(1)!.trim();
        final result = _evalExpression(arg, vars);
        output.add(result.toString());
        continue;
      }

      // For loops (simple range)
      final forMatch =
          RegExp(r'^for\s+(\w+)\s+in\s+range\((\d+)\):$').firstMatch(line);
      if (forMatch != null) {
        final varName = forMatch.group(1)!;
        final count = int.parse(forMatch.group(2)!);
        final lineIdx = lines.indexOf(line);
        // Collect indented body
        final body = <String>[];
        for (var i = lineIdx + 1; i < lines.length; i++) {
          if (lines[i].startsWith('    ') || lines[i].startsWith('\t')) {
            body.add(lines[i].trim());
          } else {
            break;
          }
        }
        for (var i = 0; i < count; i++) {
          vars[varName] = i;
          for (final bodyLine in body) {
            final bPrintMatch = RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
            if (bPrintMatch != null) {
              output.add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
            }
          }
        }
        continue;
      }

      // For loop over list
      final forListMatch =
          RegExp(r'^for\s+(\w+)\s+in\s+(\w+):$').firstMatch(line);
      if (forListMatch != null) {
        final varName = forListMatch.group(1)!;
        final listName = forListMatch.group(2)!;
        final list = vars[listName];
        if (list is List) {
          final lineIdx = lines.indexOf(line);
          final body = <String>[];
          for (var i = lineIdx + 1; i < lines.length; i++) {
            if (lines[i].startsWith('    ') || lines[i].startsWith('\t')) {
              body.add(lines[i].trim());
            } else {
              break;
            }
          }
          for (final item in list) {
            vars[varName] = item;
            for (final bodyLine in body) {
              final bPrintMatch =
                  RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
              if (bPrintMatch != null) {
                output.add(
                    _evalExpression(bPrintMatch.group(1)!, vars).toString());
              }
            }
          }
        }
        continue;
      }

      // While loop
      if (line.startsWith('while ') && line.endsWith(':')) {
        final condStr = line.substring(6, line.length - 1).trim();
        final lineIdx = lines.indexOf(line);
        final body = <String>[];
        for (var i = lineIdx + 1; i < lines.length; i++) {
          if (lines[i].startsWith('    ') || lines[i].startsWith('\t')) {
            body.add(lines[i].trim());
          } else {
            break;
          }
        }
        var safety = 0;
        while (_evalCondition(condStr, vars) && safety < 1000) {
          safety++;
          for (final bodyLine in body) {
            // Assignment in loop
            final bAssign = RegExp(r'^(\w+)\s*(-=|\+=|=)\s*(.+)$').firstMatch(bodyLine);
            if (bAssign != null && !bodyLine.startsWith('print')) {
              final vn = bAssign.group(1)!;
              final op = bAssign.group(2)!;
              final val = _evalExpression(bAssign.group(3)!, vars);
              if (op == '-=' && vars[vn] is int && val is int) {
                vars[vn] = (vars[vn] as int) - val;
              } else if (op == '+=' && vars[vn] is int && val is int) {
                vars[vn] = (vars[vn] as int) + val;
              } else {
                vars[vn] = val;
              }
              continue;
            }
            final bPrintMatch = RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
            if (bPrintMatch != null) {
              output.add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
            }
          }
        }
        continue;
      }

      // If/elif/else
      if (line.startsWith('if ') && line.endsWith(':')) {
        final condStr = line.substring(3, line.length - 1).trim();
        final lineIdx = lines.indexOf(line);
        final result = _evalCondition(condStr, vars);

        // Find body for this branch
        var i = lineIdx + 1;
        final body = <String>[];
        while (i < lines.length &&
            (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
          body.add(lines[i].trim());
          i++;
        }

        if (result) {
          for (final bodyLine in body) {
            final bPrintMatch = RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
            if (bPrintMatch != null) {
              output.add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
            }
          }
        } else {
          // Look for elif/else
          while (i < lines.length) {
            final nextLine = lines[i].trim();
            if (nextLine.startsWith('elif ') && nextLine.endsWith(':')) {
              final elifCond =
                  nextLine.substring(5, nextLine.length - 1).trim();
              i++;
              final elifBody = <String>[];
              while (i < lines.length &&
                  (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
                elifBody.add(lines[i].trim());
                i++;
              }
              if (_evalCondition(elifCond, vars)) {
                for (final bodyLine in elifBody) {
                  final bPrintMatch =
                      RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
                  if (bPrintMatch != null) {
                    output.add(
                        _evalExpression(bPrintMatch.group(1)!, vars).toString());
                  }
                }
                break;
              }
            } else if (nextLine == 'else:') {
              i++;
              final elseBody = <String>[];
              while (i < lines.length &&
                  (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
                elseBody.add(lines[i].trim());
                i++;
              }
              for (final bodyLine in elseBody) {
                final bPrintMatch =
                    RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
                if (bPrintMatch != null) {
                  output.add(
                      _evalExpression(bPrintMatch.group(1)!, vars).toString());
                }
              }
              break;
            } else {
              break;
            }
          }
        }
        continue;
      }

      // Function definition
      if (line.startsWith('def ') && line.endsWith(':')) {
        final defMatch = RegExp(r'^def\s+(\w+)\(([^)]*)\):$').firstMatch(line);
        if (defMatch != null) {
          final funcName = defMatch.group(1)!;
          final params = defMatch.group(2)!;
          final lineIdx = lines.indexOf(line);
          final body = <String>[];
          for (var i = lineIdx + 1; i < lines.length; i++) {
            if (lines[i].startsWith('    ') || lines[i].startsWith('\t')) {
              body.add(lines[i].trim());
            } else {
              break;
            }
          }
          vars['__func_$funcName'] = {
            'params': params,
            'body': body,
          };
        }
        continue;
      }
    }

    return output.join('\n');
  }

  dynamic _evalExpression(String expr, Map<String, dynamic> vars) {
    expr = expr.trim();

    // String literal
    if ((expr.startsWith('"') && expr.endsWith('"')) ||
        (expr.startsWith("'") && expr.endsWith("'"))) {
      return expr.substring(1, expr.length - 1);
    }

    // f-string
    if (expr.startsWith('f"') && expr.endsWith('"')) {
      var s = expr.substring(2, expr.length - 1);
      s = s.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) {
        final inner = m.group(1)!;
        return _evalExpression(inner, vars).toString();
      });
      return s;
    }

    // List literal
    if (expr.startsWith('[') && expr.endsWith(']')) {
      final inner = expr.substring(1, expr.length - 1);
      return inner.split(',').map((e) => _evalExpression(e.trim(), vars)).toList();
    }

    // Dict literal (simple)
    if (expr.startsWith('{') && expr.endsWith('}')) {
      final inner = expr.substring(1, expr.length - 1);
      final map = <String, dynamic>{};
      for (final pair in inner.split(',')) {
        final kv = pair.split(':');
        if (kv.length == 2) {
          final k = _evalExpression(kv[0].trim(), vars).toString();
          map[k] = _evalExpression(kv[1].trim(), vars);
        }
      }
      return map;
    }

    // type() function
    final typeMatch = RegExp(r'^type\((.+)\)$').firstMatch(expr);
    if (typeMatch != null) {
      final val = _evalExpression(typeMatch.group(1)!, vars);
      if (val is int) return "<class 'int'>";
      if (val is double) return "<class 'float'>";
      if (val is String) return "<class 'str'>";
      if (val is bool) return "<class 'bool'>";
      return "<class 'object'>";
    }

    // Function call
    final funcCallMatch = RegExp(r'^(\w+)\(([^)]*)\)$').firstMatch(expr);
    if (funcCallMatch != null) {
      final funcName = funcCallMatch.group(1)!;
      final argsStr = funcCallMatch.group(2)!;
      final funcDef = vars['__func_$funcName'];
      if (funcDef != null) {
        final paramDefs = (funcDef['params'] as String).split(',');
        final args = argsStr.isEmpty ? <String>[] : argsStr.split(',');
        final localVars = Map<String, dynamic>.from(vars);
        for (var i = 0; i < paramDefs.length; i++) {
          final param = paramDefs[i].trim();
          if (param.contains('=')) {
            final parts = param.split('=');
            final pName = parts[0].trim();
            final defaultVal = _evalExpression(parts[1].trim(), vars);
            localVars[pName] = i < args.length
                ? _evalExpression(args[i].trim(), vars)
                : defaultVal;
          } else if (i < args.length) {
            localVars[param] = _evalExpression(args[i].trim(), vars);
          }
        }
        for (final bodyLine in funcDef['body'] as List<String>) {
          if (bodyLine.startsWith('return ')) {
            return _evalExpression(bodyLine.substring(7), localVars);
          }
        }
      }
    }

    // Dict access
    final dictAccessMatch = RegExp(r'^(\w+)\[(.+)\]$').firstMatch(expr);
    if (dictAccessMatch != null) {
      final vName = dictAccessMatch.group(1)!;
      final key = _evalExpression(dictAccessMatch.group(2)!, vars);
      final dict = vars[vName];
      if (dict is Map) return dict[key.toString()];
      if (dict is List && key is int) return dict[key];
    }

    // Integer
    final intVal = int.tryParse(expr);
    if (intVal != null) return intVal;

    // Float
    final doubleVal = double.tryParse(expr);
    if (doubleVal != null) return doubleVal;

    // Bool
    if (expr == 'True') return true;
    if (expr == 'False') return false;

    // Arithmetic
    // Handle ** first (power)
    if (expr.contains('**')) {
      final parts = expr.split('**');
      if (parts.length == 2) {
        final l = _evalExpression(parts[0], vars);
        final r = _evalExpression(parts[1], vars);
        if (l is num && r is num) {
          return _intPow(l, r);
        }
      }
    }

    // Multiplication
    if (expr.contains('*') && !expr.contains('**')) {
      final parts = expr.split('*');
      if (parts.length == 2) {
        final l = _evalExpression(parts[0], vars);
        final r = _evalExpression(parts[1], vars);
        if (l is int && r is int) return l * r;
        if (l is num && r is num) return l * r;
        if (l is String && r is int) return l * r;
      }
    }

    // Addition/concat
    if (expr.contains('+')) {
      final idx = expr.lastIndexOf('+');
      final l = _evalExpression(expr.substring(0, idx), vars);
      final r = _evalExpression(expr.substring(idx + 1), vars);
      if (l is int && r is int) return l + r;
      if (l is num && r is num) return l + r;
      if (l is String && r is String) return l + r;
    }

    // Subtraction
    if (expr.contains('-') && !expr.startsWith('-')) {
      final idx = expr.lastIndexOf('-');
      if (idx > 0) {
        final l = _evalExpression(expr.substring(0, idx), vars);
        final r = _evalExpression(expr.substring(idx + 1), vars);
        if (l is int && r is int) return l - r;
        if (l is num && r is num) return l - r;
      }
    }

    // Variable lookup
    if (vars.containsKey(expr)) return vars[expr];

    return expr;
  }

  int _intPow(num base, num exp) {
    var result = 1;
    for (var i = 0; i < exp.toInt(); i++) {
      result *= base.toInt();
    }
    return result;
  }

  bool _evalCondition(String cond, Map<String, dynamic> vars) {
    // and/or
    if (cond.contains(' and ')) {
      final parts = cond.split(' and ');
      return parts.every((p) => _evalCondition(p.trim(), vars));
    }
    if (cond.contains(' or ')) {
      final parts = cond.split(' or ');
      return parts.any((p) => _evalCondition(p.trim(), vars));
    }
    if (cond.startsWith('not ')) {
      return !_evalCondition(cond.substring(4).trim(), vars);
    }

    // Comparisons
    for (final op in ['>=', '<=', '!=', '==', '>', '<']) {
      if (cond.contains(op)) {
        final parts = cond.split(op);
        if (parts.length == 2) {
          final l = _evalExpression(parts[0].trim(), vars);
          final r = _evalExpression(parts[1].trim(), vars);
          switch (op) {
            case '==':
              return l == r;
            case '!=':
              return l != r;
            case '>':
              return (l as num) > (r as num);
            case '<':
              return (l as num) < (r as num);
            case '>=':
              return (l as num) >= (r as num);
            case '<=':
              return (l as num) <= (r as num);
          }
        }
      }
    }

    // Truthy
    final val = _evalExpression(cond, vars);
    if (val is bool) return val;
    if (val is int) return val != 0;
    return val != null;
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Spell Cast Successfully!',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(
            color: AppTheme.accentGreen,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_fix_high,
                size: 64, color: AppTheme.accentGold),
            const SizedBox(height: 16),
            Text(
              '+${_lesson?.xpReward ?? 50} XP',
              style: GoogleFonts.orbitron(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.accentGold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Quest Complete!',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
            child: const Text('Continue',
                style: TextStyle(color: AppTheme.primaryCyan)),
          ),
        ],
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
        title: Text(_lesson!.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Story section
                  GlowingCard(
                    glowColor: AppTheme.primaryPurple,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_stories,
                                color: AppTheme.primaryPurple, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Story',
                              style: TextStyle(
                                color: AppTheme.primaryPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _lesson!.story,
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Concept section
                  GlowingCard(
                    glowColor: AppTheme.primaryCyan,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb,
                                color: AppTheme.primaryCyan, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Concept',
                              style: TextStyle(
                                color: AppTheme.primaryCyan,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _lesson!.concept,
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Instructions
                  GlowingCard(
                    glowColor: AppTheme.accentGold,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.task_alt,
                                color: AppTheme.accentGold, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              'Quest',
                              style: TextStyle(
                                color: AppTheme.accentGold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _lesson!.instructions,
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Code editor
                  CodeEditorWidget(controller: _codeController),
                  const SizedBox(height: 12),

                  // Output
                  if (_output.isNotEmpty)
                    GlowingCard(
                      glowColor:
                          _isCorrect ? AppTheme.accentGreen : AppTheme.accentRed,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _isCorrect ? Icons.check_circle : Icons.terminal,
                                color: _isCorrect
                                    ? AppTheme.accentGreen
                                    : AppTheme.primaryCyan,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Output',
                                style: TextStyle(
                                  color: _isCorrect
                                      ? AppTheme.accentGreen
                                      : AppTheme.primaryCyan,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.darkBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _output,
                              style: GoogleFonts.firaCode(
                                color: _isCorrect
                                    ? AppTheme.accentGreen
                                    : AppTheme.textPrimary,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),

                  // Hint toggle
                  if (!_isCorrect)
                    TextButton.icon(
                      onPressed: () => setState(() => _showHint = !_showHint),
                      icon: Icon(
                        _showHint ? Icons.visibility_off : Icons.visibility,
                        color: AppTheme.accentGold,
                        size: 18,
                      ),
                      label: Text(
                        _showHint ? 'Hide Hint' : 'Show Hint',
                        style: const TextStyle(color: AppTheme.accentGold),
                      ),
                    ),
                  if (_showHint)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppTheme.accentGold.withOpacity(0.3)),
                      ),
                      child: Text(
                        _lesson!.hint,
                        style: GoogleFonts.firaCode(
                          color: AppTheme.accentGold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Bottom run button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.darkSurface,
              border: Border(
                top: BorderSide(
                    color: AppTheme.primaryCyan.withOpacity(0.2)),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isRunning ? null : _runCode,
                  icon: Icon(_isRunning ? Icons.hourglass_top : Icons.play_arrow),
                  label: Text(_isRunning ? 'Casting...' : 'Cast Spell'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
