import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../core/avatar_palette.dart';

/// Circular white back button with the muted chevron, used on pushed screens.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.onTap, this.onColored = false});

  final VoidCallback onTap;

  /// When true, renders the translucent-white variant used on colored
  /// headers (race detail / podium).
  final bool onColored;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: onColored ? Colors.white.withValues(alpha: 0.22) : AppColors.card,
          shape: BoxShape.circle,
          boxShadow: onColored
              ? null
              : [
                  BoxShadow(
                    color: AppColors.text.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          '‹',
          style: AppText.nunito(
            size: 18,
            weight: FontWeight.w800,
            color: onColored ? Colors.white : AppColors.textMuted,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Rounded square emoji tile (race icons, group icons, connected app icons).
class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.emoji,
    required this.color,
    this.size = 44,
    this.radius = 14,
  });

  /// From an API hex string.
  factory IconTile.fromHex({
    Key? key,
    required String emoji,
    required String hexColor,
    double size = 44,
    double radius = 14,
  }) {
    return IconTile(
      key: key,
      emoji: emoji,
      color: AvatarColors.parseHex(hexColor),
      size: size,
      radius: radius,
    );
  }

  final String emoji;
  final Color color;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5, height: 1)),
    );
  }
}

/// "Baloo 2, 17-18px, w800" section title, optionally with a trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing, this.fontSize = 17});

  final String title;
  final Widget? trailing;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(child: Text(title, style: AppText.baloo(size: fontSize))),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// ▲N green / ▼N red / — muted movement indicator on leaderboard rows.
class MovementIndicator extends StatelessWidget {
  const MovementIndicator({super.key, required this.movement});

  final int movement;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (movement) {
      > 0 => ('▲$movement', AppColors.success),
      < 0 => ('▼${movement.abs()}', AppColors.danger),
      _ => ('—', AppColors.textMuted3),
    };
    return Text(
      label,
      style: AppText.nunito(size: 11.5, weight: FontWeight.w900, color: color),
    );
  }
}

/// Rounded XP progress bar with the orange→yellow gradient fill.
class XpBar extends StatelessWidget {
  const XpBar({
    super.key,
    required this.fraction,
    this.height = 12,
    this.trackColor = AppColors.border,
  });

  final double fraction;
  final double height;
  final Color trackColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Container(color: trackColor),
            FractionallySizedBox(
              widthFactor: fraction.clamp(0, 1),
              child: Container(
                decoration: const BoxDecoration(gradient: AppColors.xpGradient),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading state used by every screen while a provider resolves.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}

/// Friendly error state with a retry button, used by every screen.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😵', style: TextStyle(fontSize: 40)),
            const SizedBox(height: 12),
            Text('Something went wrong', style: AppText.baloo(size: 17)),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: AppText.nunito(size: 13, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: AppColors.primaryButtonShadow,
                ),
                child: Text('Try again', style: AppText.baloo(size: 14, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
