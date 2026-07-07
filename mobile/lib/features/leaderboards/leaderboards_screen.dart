import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/models/leaderboard_models.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/leaderboard_row.dart';
import '../../widgets/pill_tab.dart';

final leaderboardCategoryProvider =
    StateProvider<LeaderboardCategory>((ref) => LeaderboardCategory.overall);

class LeaderboardsScreen extends ConsumerWidget {
  const LeaderboardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(leaderboardCategoryProvider);
    final rowsAsync = ref.watch(leaderboardProvider(category));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Text('Leaderboards 🏆', style: AppText.baloo(size: 26)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final tab in LeaderboardCategory.values)
                  PillTab(
                    label: '${tab.icon} ${tab.label}',
                    selected: category == tab,
                    fontSize: 13.5,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                    onTap: () => ref
                        .read(leaderboardCategoryProvider.notifier)
                        .state = tab,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            rowsAsync.when(
              loading: () => const SizedBox(height: 200, child: LoadingView()),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(leaderboardProvider(category)),
              ),
              data: (rows) => Column(
                children: [
                  for (final (i, row) in rows.indexed) ...[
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
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
