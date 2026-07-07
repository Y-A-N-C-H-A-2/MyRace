import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../core/avatar_palette.dart';
import '../../core/constants.dart';
import '../../data/models/activity_models.dart';
import '../../data/models/profile_models.dart';
import '../../data/providers.dart';
import '../../widgets/animations.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/common.dart';
import '../../widgets/stat_ring.dart';

final _thousands = NumberFormat('#,###');

String _ringValue(TodayStat stat) {
  if (stat.unit == 'sessions') return '${stat.value} / ${stat.target}';
  return _thousands.format(stat.value);
}

String _relativeTime(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  return '${diff.inDays}d ago';
}

/// Home / dashboard. Below [Breakpoints.navRail] window width it renders the
/// phone layout (hero card + stat rings + scrolling feed); at or above it,
/// the wide dashboard (stat cards row + 2-up races grid), adding the
/// persistent friends column at [Breakpoints.friendsColumn]+.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= Breakpoints.navRail) {
      return _WideHome(showFeedColumn: width >= Breakpoints.friendsColumn);
    }
    return const _PhoneHome();
  }
}

// ─────────────────────────── Phone layout ───────────────────────────

class _PhoneHome extends ConsumerWidget {
  const _PhoneHome();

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
          data: (profile) => RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(profileProvider);
              ref.invalidate(todayStatsProvider);
              ref.invalidate(feedProvider);
              await ref.read(profileProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                _GreetingHeader(profile: profile),
                const SizedBox(height: 18),
                _HeroCard(profile: profile),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Today',
                  fontSize: 18,
                  trailing: Text(
                    '+${profile.pointsToday} pts so far',
                    style: AppText.nunito(
                      size: 12.5,
                      weight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const _TodayRings(),
                const SizedBox(height: 18),
                Text('Friends right now', style: AppText.baloo(size: 18)),
                const SizedBox(height: 10),
                const _FriendsFeedList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hey ${profile.name}! 👋',
                style: AppText.baloo(size: 26, height: 1.1),
              ),
              const SizedBox(height: 2),
              Text(
                profile.moodLine,
                style: AppText.nunito(size: 13.5, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.14),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Pulsing(
                child: Text('🔥', style: TextStyle(fontSize: 17, height: 1)),
              ),
              const SizedBox(width: 6),
              Text(
                '${profile.streakDays}',
                style: AppText.baloo(size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 6),
              Text(
                'day streak',
                style: AppText.nunito(
                  size: 11,
                  weight: FontWeight.w800,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Floating(
            child: UserAvatar(
              size: 92,
              colorA: profile.avatarColorA,
              colorB: profile.avatarColorB,
              bitmojiUrl: profile.bitmojiAvatarUrl,
              mood: profile.mood,
              showAccessory: true,
              showInnerShadow: true,
              moodBadge: profile.moodBadge,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: Text(
                        'Level ${profile.level} · ${profile.levelTitle}',
                        style: AppText.baloo(size: 17),
                      ),
                    ),
                    Text(
                      '${profile.xp} / ${profile.xpToNext} XP',
                      style: AppText.nunito(
                        size: 12,
                        weight: FontWeight.w800,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                XpBar(
                  fraction: profile.xpFraction,
                  trackColor: Colors.white.withValues(alpha: 0.8),
                ),
                const SizedBox(height: 7),
                Text(
                  profile.xpUnlockHint,
                  style: AppText.nunito(size: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayRings extends ConsumerWidget {
  const _TodayRings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(todayStatsProvider);
    return statsAsync.when(
      loading: () => const SizedBox(height: 130, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(todayStatsProvider)),
      data: (stats) => Row(
        children: [
          for (final (i, stat) in stats.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Column(
                  children: [
                    StatRing(
                      fraction: stat.fraction,
                      color: AvatarColors.parseHex(stat.color),
                      icon: stat.icon,
                    ),
                    const SizedBox(height: 6),
                    Text(_ringValue(stat), style: AppText.baloo(size: 15, height: 1)),
                    const SizedBox(height: 4),
                    Text(
                      stat.label,
                      textAlign: TextAlign.center,
                      style: AppText.nunito(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FriendsFeedList extends ConsumerWidget {
  const _FriendsFeedList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(feedProvider);
    return feedAsync.when(
      loading: () => const SizedBox(height: 120, child: LoadingView()),
      error: (e, _) => ErrorView(error: e, onRetry: () => ref.invalidate(feedProvider)),
      data: (items) => Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            _FeedCard(item: item),
          ],
        ],
      ),
    );
  }
}

class _FeedCard extends StatelessWidget {
  const _FeedCard({required this.item});

  final FeedItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.rowShadow,
      ),
      child: Row(
        children: [
          UserAvatar(
            size: 42,
            colorA: item.avatarColorA,
            colorB: item.avatarColorB,
            bitmojiUrl: item.bitmojiAvatarUrl,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: item.name,
                        style: AppText.nunito(
                          size: 13.5,
                          weight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      TextSpan(
                        text: ' ${item.text}',
                        style: AppText.nunito(size: 13.5, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '${_relativeTime(item.createdAt)} · ${item.pointsLabel}',
                  style: AppText.nunito(size: 11, color: AppColors.textMuted2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(item.emoji, style: const TextStyle(fontSize: 18, height: 1)),
        ],
      ),
    );
  }
}

// ─────────────────────────── Wide layout ───────────────────────────

class _WideHome extends ConsumerWidget {
  const _WideHome({required this.showFeedColumn});

  final bool showFeedColumn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: profileAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(profileProvider)),
        data: (profile) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 26, 26, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text('Hey ${profile.name}! 👋',
                              style: AppText.baloo(size: 26)),
                        ),
                        Text(
                          '+${profile.pointsToday} pts today',
                          style: AppText.nunito(
                            size: 13,
                            weight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _WideStatCards(),
                    const SizedBox(height: 18),
                    Text('Your races', style: AppText.baloo(size: 18)),
                    const SizedBox(height: 14),
                    const _WideRacesGrid(),
                  ],
                ),
              ),
            ),
            if (showFeedColumn) const _WideFeedColumn(),
          ],
        ),
      ),
    );
  }
}

class _WideStatCards extends ConsumerWidget {
  const _WideStatCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(todayStatsProvider);
    return statsAsync.when(
      loading: () => const SizedBox(height: 84, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(todayStatsProvider)),
      data: (stats) => Row(
        children: [
          for (final (i, stat) in stats.indexed) ...[
            if (i > 0) const SizedBox(width: 14),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppColors.rowShadow,
                ),
                child: Row(
                  children: [
                    Text(stat.icon,
                        style: const TextStyle(fontSize: 26, height: 1)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_ringValue(stat), style: AppText.baloo(size: 19)),
                          Text(
                            stat.label,
                            overflow: TextOverflow.ellipsis,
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
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WideRacesGrid extends ConsumerWidget {
  const _WideRacesGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final racesAsync = ref.watch(myRacesProvider);
    return racesAsync.when(
      loading: () => const SizedBox(height: 120, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(myRacesProvider)),
      data: (races) {
        final tiles = <Widget>[
          for (final race in races)
            GestureDetector(
              onTap: () => context.go('/races/${race.id}'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppColors.rowShadow,
                ),
                child: Row(
                  children: [
                    IconTile.fromHex(
                      emoji: race.icon,
                      hexColor: race.tileColor,
                      size: 40,
                      radius: 12,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(race.name,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.baloo(size: 15)),
                          Text(
                            '${race.category.label} · ${race.playerCount} racers · ${race.timeLeftLabel} left',
                            overflow: TextOverflow.ellipsis,
                            style: AppText.nunito(
                              size: 11.5,
                              weight: FontWeight.w800,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('#${race.yourRank}',
                        style: AppText.baloo(size: 16, color: AppColors.primary)),
                  ],
                ),
              ),
            ),
          GestureDetector(
            onTap: () => context.go('/races/create'),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFE8D5BC),
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '+ Create a race',
                style: AppText.baloo(size: 14, color: AppColors.chevronMuted),
              ),
            ),
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final tileWidth = (constraints.maxWidth - 14) / 2;
            return Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final tile in tiles)
                  SizedBox(width: tileWidth, height: 72, child: tile),
              ],
            );
          },
        );
      },
    );
  }
}

class _WideFeedColumn extends ConsumerWidget {
  const _WideFeedColumn();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(feedProvider);
    return Container(
      width: 290,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        border: const Border(
          left: BorderSide(color: AppColors.border, width: 1.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: feedAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) =>
            ErrorView(error: e, onRetry: () => ref.invalidate(feedProvider)),
        data: (items) => ListView(
          children: [
            Text('Friends right now', style: AppText.baloo(size: 16)),
            const SizedBox(height: 12),
            for (final item in items) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      size: 32,
                      colorA: item.avatarColorA,
                      colorB: item.avatarColorB,
                      bitmojiUrl: item.bitmojiAvatarUrl,
                      showFace: false,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: item.name,
                              style: AppText.nunito(
                                size: 12,
                                weight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            TextSpan(
                              text: ' ${item.text} ${item.emoji}',
                              style: AppText.nunito(
                                  size: 12,
                                  weight: FontWeight.w800,
                                  height: 1.35),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
