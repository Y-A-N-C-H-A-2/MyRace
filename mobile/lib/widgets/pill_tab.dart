import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';

/// Pill-shaped tab used on Races ("My races" / "Browse open") and
/// Leaderboards category tabs. Active = dark filled with cream text,
/// inactive = white with muted text.
class PillTab extends StatelessWidget {
  const PillTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
    this.fontSize = 14,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final EdgeInsets padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: padding,
        decoration: BoxDecoration(
          color: selected ? AppColors.text : AppColors.card,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: AppText.baloo(
            size: fontSize,
            color: selected ? AppColors.bg : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
