import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_text.dart';
import '../data/models/race_models.dart';
import 'user_avatar.dart';
import 'common.dart';

/// Card for a race the user is in ("My races" tab).
class RaceCard extends StatelessWidget {
  const RaceCard({super.key, required this.race, required this.onTap});

  final MyRace race;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          boxShadow: AppColors.cardShadow,
        ),
        child: Column(
          children: [
            Row(
              children: [
                IconTile.fromHex(emoji: race.icon, hexColor: race.tileColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(race.name, style: AppText.baloo(size: 16)),
                      Text(
                        race.groupLabel,
                        style: AppText.nunito(size: 12, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '#${race.yourRank}',
                      style: AppText.baloo(size: 16, color: AppColors.primary),
                    ),
                    Text(
                      'your rank',
                      style: AppText.nunito(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: AppColors.textMuted2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SizedBox(
                      height: 26,
                      width: race.previewAvatars.isEmpty
                          ? 0
                          : 26.0 + (race.previewAvatars.length - 1) * 20.0,
                      child: Stack(
                        children: [
                          for (var i = 0; i < race.previewAvatars.length; i++)
                            Positioned(
                              left: i * 20.0,
                              child: UserAvatar(
                                size: 26,
                                colorA: race.previewAvatars[i].avatarColorA,
                                colorB: race.previewAvatars[i].avatarColorB,
                                bitmojiUrl: race.previewAvatars[i].bitmojiAvatarUrl,
                                showFace: false,
                                borderColor: Colors.white,
                                borderWidth: 2,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${race.playerCount} racers',
                      style: AppText.nunito(
                        size: 12,
                        weight: FontWeight.w800,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '⏱ ${race.timeLeftLabel}',
                    style: AppText.nunito(
                      size: 12,
                      weight: FontWeight.w900,
                      color: AppColors.primaryLightText,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
