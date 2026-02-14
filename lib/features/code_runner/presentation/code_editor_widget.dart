import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pyventure/core/theme/app_theme.dart';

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
                Icon(Icons.code_rounded, size: 14, color: AppTheme.textM),
                const SizedBox(width: 6),
                Text(
                  'spell.py',
                  style: GoogleFonts.jetBrainsMono(
                    color: AppTheme.textM,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              maxLines: null,
              minLines: 8,
              style: GoogleFonts.jetBrainsMono(
                color: AppTheme.textH,
                fontSize: 13,
                height: 1.7,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                isDense: true,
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
