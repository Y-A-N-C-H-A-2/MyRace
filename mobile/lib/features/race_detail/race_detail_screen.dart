import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/leaderboard_row.dart';

class RaceDetailScreen extends ConsumerWidget {
  const RaceDetailScreen({super.key, required this.raceId});

  final String raceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(raceDetailProvider(raceId));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: detailAsync.when(
        loading: () => const SafeArea(child: LoadingView()),
        error: (e, _) => SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  child: AppBackButton(onTap: () => context.pop()),
                ),
              ),
              Expanded(
                child: ErrorView(
                  error: e,
                  onRetry: () => ref.invalidate(raceDetailProvider(raceId)),
                ),
              ),
            ],
          ),
        ),
        data: (detail) => RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            ref.invalidate(raceDetailProvider(raceId));
            await ref.read(raceDetailProvider(raceId).future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              // Colored gradient header.
              Container(
                decoration:
                    const BoxDecoration(gradient: AppColors.raceHeaderGradient),
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.paddingOf(context).top + 14,
                  20,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppBackButton(onTap: () => context.pop(), onColored: true),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                detail.name,
                                style: AppText.baloo(
                                    size: 22, color: Colors.white, height: 1.1),
                              ),
                              Text(
                                '${detail.groupLabel} · ${detail.playerCount} racers',
                                style: AppText.nunito(
                                  size: 12.5,
                                  weight: FontWeight.w800,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              Text(
                                detail.timeLeftLabel,
                                style: AppText.baloo(
                                    size: 15, color: Colors.white, height: 1),
                              ),
                              Text(
                                'left',
                                style: AppText.nunito(
                                  size: 10,
                                  weight: FontWeight.w800,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => context.go('/races/$raceId/podium'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          "🏆 Last week's results ›",
                          style: AppText.baloo(
                              size: 12.5, color: AppColors.primaryLightText),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Ranked rows.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  children: [
                    for (final (i, row) in detail.rows.indexed) ...[
                      if (i > 0) const SizedBox(height: 8),
                      RankedRow(
                        rank: row.rank,
                        name: row.name,
                        avatarColorA: row.avatarColorA,
                        avatarColorB: row.avatarColorB,
                      bitmojiUrl: row.bitmojiAvatarUrl,
                        score: row.score,
                        movement: row.movement,
                        isYou: row.isYou,
                        subtext: row.subtext,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
