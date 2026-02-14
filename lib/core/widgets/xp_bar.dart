import 'package:flutter/material.dart';
import 'package:pyventure/core/theme/app_theme.dart';

class XpBar extends StatelessWidget {
  final double progress;
  final int currentXp;
  final int maxXp;
  final int level;

  const XpBar({
    super.key,
    required this.progress,
    required this.currentXp,
    required this.maxXp,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Lv. $level',
              style: const TextStyle(
                color: AppTheme.accent,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            Text(
              '$currentXp / $maxXp xp',
              style: const TextStyle(color: AppTheme.textM, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: AppTheme.ink,
            color: AppTheme.accent,
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
