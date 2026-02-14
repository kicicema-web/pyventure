import 'package:flutter/material.dart';
import 'package:pyventure/core/theme/app_theme.dart';

class GlowingCard extends StatelessWidget {
  final Widget child;
  final Color glowColor;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  const GlowingCard({
    super.key,
    required this.child,
    this.glowColor = AppTheme.primaryCyan,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: glowColor.withOpacity(0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: glowColor.withOpacity(0.1),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
