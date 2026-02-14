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
    text: '# Free coding mode!\n# Write any Python here\n\nprint("Hello, Scriptomancer!")\n',
  );
  String _output = '';

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _runCode() {
    // Reuse the same simple Python simulator
    final code = _codeController.text;
    final lines = code.split('\n');
    final output = <String>[];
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

        // f-string
        if (arg.startsWith('f"') && arg.endsWith('"')) {
          var s = arg.substring(2, arg.length - 1);
          s = s.replaceAllMapped(RegExp(r'\{([^}]+)\}'), (m) {
            final inner = m.group(1)!;
            return (vars[inner] ?? inner).toString();
          });
          output.add(s);
        } else if ((arg.startsWith('"') && arg.endsWith('"')) ||
            (arg.startsWith("'") && arg.endsWith("'"))) {
          output.add(arg.substring(1, arg.length - 1));
        } else if (vars.containsKey(arg)) {
          output.add(vars[arg].toString());
        } else {
          // Try arithmetic
          final parts = arg.split('+').map((p) => p.trim()).toList();
          if (parts.length > 1) {
            try {
              final nums = parts.map((p) {
                if (vars.containsKey(p)) return vars[p] as num;
                return num.parse(p);
              }).toList();
              output.add(nums.reduce((a, b) => a + b).toString());
            } catch (_) {
              output.add(arg);
            }
          } else {
            output.add(arg);
          }
        }
      }
    }

    setState(() => _output = output.join('\n'));
  }

  void _clearCode() {
    _codeController.clear();
    setState(() => _output = '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Free Code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearCode,
            tooltip: 'Clear',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CodeEditorWidget(controller: _codeController),
            ),
          ),
          // Output panel
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.darkBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentGreen.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.terminal,
                          color: AppTheme.accentGreen, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Output',
                        style: GoogleFonts.firaCode(
                          color: AppTheme.accentGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        _output.isEmpty ? '> Awaiting spell...' : _output,
                        style: GoogleFonts.firaCode(
                          color: _output.isEmpty
                              ? AppTheme.textSecondary
                              : AppTheme.textPrimary,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Run button
          Container(
            padding: const EdgeInsets.all(16),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _runCode,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Run Code'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
