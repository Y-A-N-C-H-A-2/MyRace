import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';

/// Solid orange pill button with the brand glow, e.g. "+ Create a race".
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
    this.fontSize = 14,
  });

  final String label;
  final VoidCallback onTap;
  final EdgeInsets padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(999),
          boxShadow: AppColors.primaryButtonShadow,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.baloo(size: fontSize, color: Colors.white),
        ),
      ),
    );
  }
}

/// Full-width gradient CTA button, e.g. "Create race 🏁" and the auth
/// submit buttons. Shows a spinner while [busy].
class GradientCtaButton extends StatelessWidget {
  const GradientCtaButton({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: busy ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: BoxDecoration(
          gradient: AppColors.ctaGradient,
          borderRadius: BorderRadius.circular(999),
          boxShadow: AppColors.ctaButtonShadow,
        ),
        alignment: Alignment.center,
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : Text(label, style: AppText.baloo(size: 17, color: Colors.white)),
      ),
    );
  }
}

/// Small pill action button that flips between an "act" and a "done" state
/// (Join → Joined ✓, + Add → Added ✓, Connect → Connected ✓).
class JoinPillButton extends StatelessWidget {
  const JoinPillButton({
    super.key,
    required this.label,
    required this.doneLabel,
    required this.done,
    required this.onTap,
  });

  final String label;
  final String doneLabel;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: done ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
        decoration: BoxDecoration(
          color: done ? AppColors.successLight : AppColors.primary,
          borderRadius: BorderRadius.circular(999),
          boxShadow: done ? null : AppColors.primaryButtonShadow,
        ),
        child: Text(
          done ? doneLabel : label,
          style: AppText.baloo(
            size: 13.5,
            color: done ? AppColors.success : Colors.white,
          ),
        ),
      ),
    );
  }
}
