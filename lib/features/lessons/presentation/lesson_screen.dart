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
    final output = _simulatePython(_codeController.text);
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
                        Text(
                          _output,
                          style: GoogleFonts.jetBrainsMono(
                            color: AppTheme.textH,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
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
                    child: Text(
                      _lesson.hint,
                      style: GoogleFonts.jetBrainsMono(
                        color: AppTheme.gold,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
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

  // ---- Python simulator (unchanged logic) ----

  String _simulatePython(String code) {
    final lines = code.split('\n');
    final output = <String>[];
    final vars = <String, dynamic>{};

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      final assignMatch = RegExp(r'^(\w+)\s*=\s*(.+)$').firstMatch(line);
      if (assignMatch != null && !line.startsWith('print')) {
        final name = assignMatch.group(1)!;
        final value = _evalExpression(assignMatch.group(2)!, vars);
        vars[name] = value;
        continue;
      }

      final printMatch = RegExp(r'^print\((.+)\)$').firstMatch(line);
      if (printMatch != null) {
        final arg = printMatch.group(1)!.trim();
        final result = _evalExpression(arg, vars);
        output.add(result.toString());
        continue;
      }

      final forMatch =
          RegExp(r'^for\s+(\w+)\s+in\s+range\((\d+)\):$').firstMatch(line);
      if (forMatch != null) {
        final varName = forMatch.group(1)!;
        final count = int.parse(forMatch.group(2)!);
        final lineIdx = lines.indexOf(line);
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
            final bAssign =
                RegExp(r'^(\w+)\s*(-=|\+=|=)\s*(.+)$').firstMatch(bodyLine);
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
            final bPrintMatch =
                RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
            if (bPrintMatch != null) {
              output
                  .add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
            }
          }
        }
        continue;
      }

      if (line.startsWith('if ') && line.endsWith(':')) {
        final condStr = line.substring(3, line.length - 1).trim();
        final lineIdx = lines.indexOf(line);
        final result = _evalCondition(condStr, vars);

        var i = lineIdx + 1;
        final body = <String>[];
        while (i < lines.length &&
            (lines[i].startsWith('    ') || lines[i].startsWith('\t'))) {
          body.add(lines[i].trim());
          i++;
        }

        if (result) {
          for (final bodyLine in body) {
            final bPrintMatch =
                RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
            if (bPrintMatch != null) {
              output
                  .add(_evalExpression(bPrintMatch.group(1)!, vars).toString());
            }
          }
        } else {
          while (i < lines.length) {
            final nextLine = lines[i].trim();
            if (nextLine.startsWith('elif ') && nextLine.endsWith(':')) {
              final elifCond =
                  nextLine.substring(5, nextLine.length - 1).trim();
              i++;
              final elifBody = <String>[];
              while (i < lines.length &&
                  (lines[i].startsWith('    ') ||
                      lines[i].startsWith('\t'))) {
                elifBody.add(lines[i].trim());
                i++;
              }
              if (_evalCondition(elifCond, vars)) {
                for (final bodyLine in elifBody) {
                  final bPrintMatch =
                      RegExp(r'^print\((.+)\)$').firstMatch(bodyLine);
                  if (bPrintMatch != null) {
                    output.add(
                        _evalExpression(bPrintMatch.group(1)!, vars)
                            .toString());
                  }
                }
                break;
              }
            } else if (nextLine == 'else:') {
              i++;
              final elseBody = <String>[];
              while (i < lines.length &&
                  (lines[i].startsWith('    ') ||
                      lines[i].startsWith('\t'))) {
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

      if (line.startsWith('def ') && line.endsWith(':')) {
        final defMatch =
            RegExp(r'^def\s+(\w+)\(([^)]*)\):$').firstMatch(line);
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
          vars['__func_$funcName'] = {'params': params, 'body': body};
        }
        continue;
      }
    }

    return output.join('\n');
  }

  dynamic _evalExpression(String expr, Map<String, dynamic> vars) {
    expr = expr.trim();

    if ((expr.startsWith('"') && expr.endsWith('"')) ||
        (expr.startsWith("'") && expr.endsWith("'"))) {
      return expr.substring(1, expr.length - 1);
    }

    if (expr.startsWith('f"') && expr.endsWith('"')) {
      var s = expr.substring(2, expr.length - 1);
      s = s.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) {
        return _evalExpression(m.group(1)!, vars).toString();
      });
      return s;
    }

    if (expr.startsWith('[') && expr.endsWith(']')) {
      final inner = expr.substring(1, expr.length - 1);
      return inner
          .split(',')
          .map((e) => _evalExpression(e.trim(), vars))
          .toList();
    }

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

    final typeMatch = RegExp(r'^type\((.+)\)$').firstMatch(expr);
    if (typeMatch != null) {
      final val = _evalExpression(typeMatch.group(1)!, vars);
      if (val is int) return "<class 'int'>";
      if (val is double) return "<class 'float'>";
      if (val is String) return "<class 'str'>";
      if (val is bool) return "<class 'bool'>";
      return "<class 'object'>";
    }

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

    final dictAccessMatch = RegExp(r'^(\w+)\[(.+)\]$').firstMatch(expr);
    if (dictAccessMatch != null) {
      final vName = dictAccessMatch.group(1)!;
      final key = _evalExpression(dictAccessMatch.group(2)!, vars);
      final dict = vars[vName];
      if (dict is Map) return dict[key.toString()];
      if (dict is List && key is int) return dict[key];
    }

    final intVal = int.tryParse(expr);
    if (intVal != null) return intVal;
    final doubleVal = double.tryParse(expr);
    if (doubleVal != null) return doubleVal;
    if (expr == 'True') return true;
    if (expr == 'False') return false;

    if (expr.contains('**')) {
      final parts = expr.split('**');
      if (parts.length == 2) {
        final l = _evalExpression(parts[0], vars);
        final r = _evalExpression(parts[1], vars);
        if (l is num && r is num) {
          var result = 1;
          for (var i = 0; i < r.toInt(); i++) result *= l.toInt();
          return result;
        }
      }
    }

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

    if (expr.contains('+')) {
      final idx = expr.lastIndexOf('+');
      final l = _evalExpression(expr.substring(0, idx), vars);
      final r = _evalExpression(expr.substring(idx + 1), vars);
      if (l is int && r is int) return l + r;
      if (l is num && r is num) return l + r;
      if (l is String && r is String) return l + r;
    }

    if (expr.contains('-') && !expr.startsWith('-')) {
      final idx = expr.lastIndexOf('-');
      if (idx > 0) {
        final l = _evalExpression(expr.substring(0, idx), vars);
        final r = _evalExpression(expr.substring(idx + 1), vars);
        if (l is int && r is int) return l - r;
        if (l is num && r is num) return l - r;
      }
    }

    if (vars.containsKey(expr)) return vars[expr];
    return expr;
  }

  bool _evalCondition(String cond, Map<String, dynamic> vars) {
    if (cond.contains(' and ')) {
      return cond.split(' and ').every((p) => _evalCondition(p.trim(), vars));
    }
    if (cond.contains(' or ')) {
      return cond.split(' or ').any((p) => _evalCondition(p.trim(), vars));
    }
    if (cond.startsWith('not ')) {
      return !_evalCondition(cond.substring(4).trim(), vars);
    }

    for (final op in ['>=', '<=', '!=', '==', '>', '<']) {
      if (cond.contains(op)) {
        final parts = cond.split(op);
        if (parts.length == 2) {
          final l = _evalExpression(parts[0].trim(), vars);
          final r = _evalExpression(parts[1].trim(), vars);
          switch (op) {
            case '==': return l == r;
            case '!=': return l != r;
            case '>': return (l as num) > (r as num);
            case '<': return (l as num) < (r as num);
            case '>=': return (l as num) >= (r as num);
            case '<=': return (l as num) <= (r as num);
          }
        }
      }
    }

    final val = _evalExpression(cond, vars);
    if (val is bool) return val;
    if (val is int) return val != 0;
    return val != null;
  }
}
