import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/services/python_simulator.dart';
import 'package:pyventure/core/theme/app_theme.dart';
import 'package:pyventure/features/code_runner/presentation/code_editor_widget.dart';

/// Cached font styles.
final _outputLabelStyle = GoogleFonts.jetBrainsMono(
  color: AppTheme.textM,
  fontSize: 11,
  fontWeight: FontWeight.w600,
);
final _outputTextStyle = GoogleFonts.jetBrainsMono(
  color: AppTheme.textH,
  fontSize: 13,
  height: 1.6,
);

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

  Future<void> _runCode() async {
    final output = await simulatePythonAsync(_codeController.text);
    if (mounted) setState(() => _output = output);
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
                      Text('output', style: _outputLabelStyle),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Text(
                        _output.isEmpty ? '' : _output,
                        style: _outputTextStyle,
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
