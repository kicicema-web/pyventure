import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/theme/app_theme.dart';

/// Cached font styles — created once.
final _labelStyle = GoogleFonts.jetBrainsMono(
  color: AppTheme.textM,
  fontSize: 12,
);
final _editorStyle = GoogleFonts.jetBrainsMono(
  color: AppTheme.textH,
  fontSize: 13,
  height: 1.7,
);

class CodeEditorWidget extends StatelessWidget {
  final TextEditingController controller;
  final bool readOnly;

  const CodeEditorWidget({
    super.key,
    required this.controller,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1B1B2F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.card, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.card.withOpacity(0.5),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.code_rounded, size: 14, color: AppTheme.textM),
                const SizedBox(width: 6),
                Text('spell.py', style: _labelStyle),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              maxLines: 20,
              minLines: 8,
              maxLength: 2000,
              style: _editorStyle,
              decoration: const InputDecoration(
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                isDense: true,
                counterText: '',
              ),
              keyboardType: TextInputType.multiline,
              cursorColor: AppTheme.accent,
            ),
          ),
        ],
      ),
    );
  }
}
