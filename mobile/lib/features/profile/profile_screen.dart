import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/providers.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';
import '../auth/auth_controller.dart';

final _thousands = NumberFormat('#,###');

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) =>
              ErrorView(error: e, onRetry: () => ref.invalidate(profileProvider)),
          data: (profile) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              // Header: avatar + name + level line + thin XP bar.
              Row(
                children: [
                  UserAvatar(
                    size: 84,
                    colorA: profile.avatarColorA,
                    colorB: profile.avatarColorB,
                    bitmojiUrl: profile.bitmojiAvatarUrl,
                    mood: profile.mood,
                    showAccessory: true,
                    showInnerShadow: true,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${profile.name} 🏁', style: AppText.baloo(size: 22)),
                        Text(
                          'Level ${profile.level} · ${profile.levelTitle} · ${_thousands.format(profile.totalPoints)} pts',
                          style: AppText.nunito(
                            size: 13,
                            weight: FontWeight.w800,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        XpBar(fraction: profile.xpFraction, height: 10),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BitmojiCard(connected: profile.bitmojiAvatarUrl != null),
              if (profile.bitmojiAvatarUrl == null) ...[
                const SizedBox(height: 16),
                Text('Dress up your blob', style: AppText.baloo(size: 17)),
                const SizedBox(height: 8),
                const _OutfitsRow(),
              ],
              const SizedBox(height: 16),
              const _TrophyCase(),
              const SizedBox(height: 16),
              const _PersonalStats(),
              const SizedBox(height: 16),
              // Connected apps row.
              GestureDetector(
                onTap: () => context.go('/profile/connected-apps'),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppColors.rowShadow,
                  ),
                  child: Row(
                    children: [
                      const IconTile(
                          emoji: '🔗', color: AppColors.successLight, size: 42),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Connected apps',
                                style: AppText.nunito(
                                    size: 14.5, weight: FontWeight.w800)),
                            Text(
                              'Apple Health & Google Fit syncing',
                              style: AppText.nunito(
                                  size: 11.5, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Text('›',
                          style: AppText.nunito(
                              size: 16,
                              weight: FontWeight.w800,
                              color: AppColors.textMuted3)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Sign out (auth affordance, not in the original design).
              Center(
                child: GestureDetector(
                  onTap: () =>
                      ref.read(authControllerProvider.notifier).logout(),
                  child: Text(
                    'Sign out',
                    style: AppText.nunito(
                      size: 13,
                      weight: FontWeight.w800,
                      color: AppColors.textMuted2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Use your Bitmoji" card: connects Snapchat via OAuth, or shows the linked
/// state with an unlink action. While linked, the blob outfit section is
/// hidden (Bitmoji are styled in Snapchat, not here).
class _BitmojiCard extends ConsumerWidget {
  const _BitmojiCard({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectState = ref.watch(snapchatConnectControllerProvider);
    final busy = connectState.isLoading;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBD1), // Snapchat yellow tint
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Text('👻', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  connected ? 'Bitmoji linked' : 'Use your Bitmoji',
                  style: AppText.nunito(size: 14.5, weight: FontWeight.w800),
                ),
                Text(
                  connected
                      ? 'Styled in Snapchat · shown everywhere in MyRace'
                      : 'Connect Snapchat to race as your Bitmoji',
                  style: AppText.nunito(size: 11.5, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (busy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          else
            JoinPillButton(
              label: connected ? 'Unlink' : 'Connect',
              doneLabel: '',
              done: false,
              onTap: () async {
                final controller =
                    ref.read(snapchatConnectControllerProvider.notifier);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  if (connected) {
                    await controller.disconnect();
                  } else {
                    await controller.connect();
                    messenger.showSnackBar(const SnackBar(
                        content: Text('Bitmoji connected 🎉')));
                  }
                } catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text('$e')));
                }
              },
            ),
        ],
      ),
    );
  }
}

class _OutfitsRow extends ConsumerWidget {
  const _OutfitsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfitsAsync = ref.watch(outfitsProvider);
    return outfitsAsync.when(
      loading: () => const SizedBox(height: 80, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(outfitsProvider)),
      data: (outfits) => SizedBox(
        height: 78,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: outfits.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, i) {
            final outfit = outfits[i];
            return Opacity(
              opacity: outfit.unlocked ? 1 : 0.45,
              child: Container(
                constraints: const BoxConstraints(minWidth: 64),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppColors.rowShadow,
                  border: Border.all(
                    width: 2,
                    color: outfit.unlocked
                        ? AppColors.borderStrong
                        : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(outfit.emoji,
                        style: const TextStyle(fontSize: 22, height: 1.1)),
                    const SizedBox(height: 4),
                    Text(
                      outfit.unlocked
                          ? outfit.label
                          : '${outfit.label} · ${outfit.unlockHint ?? "locked"}',
                      style: AppText.nunito(
                        size: 10.5,
                        weight: FontWeight.w900,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrophyCase extends ConsumerWidget {
  const _TrophyCase();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trophiesAsync = ref.watch(trophiesProvider);
    return trophiesAsync.when(
      loading: () => const SizedBox(height: 120, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(trophiesProvider)),
      data: (trophyCase) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Trophy case',
            trailing: Text(
              '🥇 ${trophyCase.summary.gold} · 🥈 ${trophyCase.summary.silver} · 🥉 ${trophyCase.summary.bronze}',
              style: AppText.nunito(
                size: 12,
                weight: FontWeight.w900,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.95,
            children: [
              for (final trophy in trophyCase.trophies)
                Opacity(
                  opacity: trophy.unlocked ? 1 : 0.45,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    decoration: BoxDecoration(
                      color: trophy.unlocked
                          ? AppColors.card
                          : AppColors.border.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: trophy.unlocked ? AppColors.rowShadow : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(trophy.unlocked ? trophy.emoji : '🔒',
                            style:
                                const TextStyle(fontSize: 24, height: 1.1)),
                        const SizedBox(height: 4),
                        Text(
                          trophy.label,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.nunito(
                            size: 9.5,
                            weight: FontWeight.w900,
                            color: AppColors.textMuted,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonalStats extends ConsumerWidget {
  const _PersonalStats();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(personalStatsProvider);
    return statsAsync.when(
      loading: () => const SizedBox(height: 120, child: LoadingView()),
      error: (e, _) => ErrorView(
          error: e, onRetry: () => ref.invalidate(personalStatsProvider)),
      data: (stats) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.6,
        children: [
          for (final stat in stats)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppColors.rowShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(stat.val,
                      style: AppText.baloo(size: 18, color: AppColors.primary)),
                  Text(
                    stat.label,
                    style: AppText.nunito(
                      size: 11.5,
                      weight: FontWeight.w800,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
