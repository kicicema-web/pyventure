import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/features/code_runner/presentation/code_editor_widget.dart';

class CodeRunnerScreen extends StatefulWidget {
  const CodeRunnerScreen({super.key});

  @override
  State<CodeRunnerScreen> createState() => _CodeRunnerScreenState();
}

class _CodeRunnerScreenState extends State<CodeRunnerScreen> {
  final _codeController = TextEditingController(
    text: '# try anything\n\nprint("hello world")\n',
  );
  String _output = '';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _runCode() {
    final code = _codeController.text;
    final lines = code.split('\n');
    final out = <String>[];
    final vars = <String, dynamic>{};

    for (var line in lines) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      final assignMatch = RegExp(r'^(\w+)\s*=\s*(.+)$').firstMatch(line);
      if (assignMatch != null && !line.startsWith('print')) {
        final name = assignMatch.group(1)!;
        var value = assignMatch.group(2)!.trim();
        if ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'"))) {
          vars[name] = value.substring(1, value.length - 1);
        } else {
          vars[name] = int.tryParse(value) ?? double.tryParse(value) ?? value;
        }
        continue;
      }

      final printMatch = RegExp(r'^print\((.+)\)$').firstMatch(line);
      if (printMatch != null) {
        var arg = printMatch.group(1)!.trim();
        if (arg.startsWith('f"') && arg.endsWith('"')) {
          var s = arg.substring(2, arg.length - 1);
          s = s.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) {
            return (vars[m.group(1)!] ?? m.group(1)!).toString();
          });
          out.add(s);
        } else if ((arg.startsWith('"') && arg.endsWith('"')) ||
            (arg.startsWith("'") && arg.endsWith("'"))) {
          out.add(arg.substring(1, arg.length - 1));
        } else if (vars.containsKey(arg)) {
          out.add(vars[arg].toString());
        } else {
          out.add(arg);
        }
      }
    }

    setState(() => _output = out.join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sandbox'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            onPressed: () {
              _codeController.clear();
              setState(() => _output = '');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: CodeEditorWidget(controller: _codeController),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1B2F),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.card),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.terminal_rounded,
                          size: 14, color: AppTheme.textM),
                      const SizedBox(width: 6),
                      Text(
                        'output',
                        style: GoogleFonts.jetBrainsMono(
                          color: AppTheme.textM,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        _output.isEmpty ? '' : _output,
                        style: GoogleFonts.jetBrainsMono(
                          color: AppTheme.textH,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _runCode,
                  child: const Text('Run'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
