import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import 'user_avatar.dart';
import 'common.dart';

/// Ranked row shared by Race detail and Leaderboards: rank number, blob
/// avatar, name (+ optional subtext), score, movement indicator. The current
/// user's row is highlighted with the light-orange bg + yellow border.
class RankedRow extends StatelessWidget {
  const RankedRow({
    super.key,
    required this.rank,
    required this.name,
    required this.avatarColorA,
    required this.avatarColorB,
    this.bitmojiUrl,
    required this.score,
    required this.movement,
    required this.isYou,
    this.subtext,
  });

  final int rank;
  final String name;
  final String avatarColorA;
  final String avatarColorB;
  final String? bitmojiUrl;
  final String score;
  final int movement;
  final bool isYou;
  final String? subtext;

  @override
  Widget build(BuildContext context) {
    final rankColor = rank <= 3 ? AppColors.primary : AppColors.textMuted2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: isYou ? AppColors.rowYouBg : AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          width: 2,
          color: isYou ? AppColors.borderStrongAlt : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$rank',
              textAlign: TextAlign.center,
              style: AppText.baloo(size: 16, color: rankColor),
            ),
          ),
          const SizedBox(width: 12),
          UserAvatar(size: 40, colorA: avatarColorA, colorB: avatarColorB, bitmojiUrl: bitmojiUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppText.nunito(size: 14.5, weight: FontWeight.w800),
                ),
                if (subtext != null && subtext!.isNotEmpty)
                  Text(
                    subtext!,
                    style: AppText.nunito(size: 11.5, color: AppColors.textMuted2),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(score, style: AppText.baloo(size: 15)),
              MovementIndicator(movement: movement),
            ],
          ),
        ],
      ),
    );
  }
}
