import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Level $level',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.primaryCyan,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              '$currentXp / $maxXp XP',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearPercentIndicator(
          padding: EdgeInsets.zero,
          lineHeight: 10,
          percent: progress.clamp(0.0, 1.0),
          backgroundColor: AppTheme.darkCard,
          linearGradient: const LinearGradient(
            colors: [AppTheme.primaryCyan, AppTheme.primaryPurple],
          ),
          barRadius: const Radius.circular(5),
          animation: true,
          animationDuration: 600,
        ),
      ],
    );
  }
}
