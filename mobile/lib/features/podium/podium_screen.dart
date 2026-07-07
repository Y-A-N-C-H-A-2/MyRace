import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/models/race_models.dart';
import '../../data/providers.dart';
import '../../widgets/animations.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/common.dart';
import 'confetti.dart';

class PodiumScreen extends ConsumerWidget {
  const PodiumScreen({super.key, required this.raceId});

  final String raceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final podiumAsync = ref.watch(podiumProvider(raceId));

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.podiumGradient),
        child: podiumAsync.when(
          loading: () => const SafeArea(
            child: Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
          error: (e, _) => SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: AppBackButton(
                        onTap: () => context.pop(), onColored: true),
                  ),
                ),
                Expanded(
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      textTheme: Theme.of(context).textTheme.apply(
                            bodyColor: Colors.white,
                            displayColor: Colors.white,
                          ),
                    ),
                    child: ErrorView(
                      error: e,
                      onRetry: () => ref.invalidate(podiumProvider(raceId)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          data: (result) => Stack(
            children: [
              _PodiumContent(raceId: raceId, result: result),
              const Positioned.fill(child: ConfettiOverlay()),
            ],
          ),
        ),
      ),
    );
  }
}

class _PodiumContent extends StatelessWidget {
  const _PodiumContent({required this.raceId, required this.result});

  final String raceId;
  final PodiumResult result;

  @override
  Widget build(BuildContext context) {
    // Display order: silver, gold, bronze (left → right).
    PodiumEntry? byPlace(int place) {
      for (final entry in result.podium) {
        if (entry.place == place) return entry;
      }
      return null;
    }

    final ordered = [byPlace(2), byPlace(1), byPlace(3)].whereType<PodiumEntry>();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.paddingOf(context).top + 12, 20, 0),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child:
                      AppBackButton(onTap: () => context.pop(), onColored: true),
                ),
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        result.periodLabel.toUpperCase(),
                        style: AppText.nunito(
                          size: 12,
                          weight: FontWeight.w900,
                          color: Colors.white.withValues(alpha: 0.75),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Race finished! 🎉',
              textAlign: TextAlign.center,
              style: AppText.baloo(size: 28, color: Colors.white),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 0),
            child: PopIn(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final entry in ordered) ...[
                    _PodiumColumn(entry: entry),
                    if (entry.place != 3) const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Bonus medals', style: AppText.baloo(size: 17)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.6,
                  children: [
                    for (final medal in result.bonusMedals)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppColors.rowShadow,
                        ),
                        child: Row(
                          children: [
                            Text(medal.emoji,
                                style:
                                    const TextStyle(fontSize: 24, height: 1)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    medal.title,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.nunito(
                                        size: 12.5, weight: FontWeight.w900),
                                  ),
                                  Text(
                                    medal.who,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.nunito(
                                        size: 11.5,
                                        color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.purpleLight,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    result.yourResultLine,
                    textAlign: TextAlign.center,
                    style: AppText.nunito(
                      size: 13,
                      weight: FontWeight.w800,
                      color: AppColors.purple,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({required this.entry});

  final PodiumEntry entry;

  static const _riserColors = {
    1: Color(0xFFFFD34D),
    2: Color(0xFFE4E7EE),
    3: Color(0xFFE0A970),
  };

  static const _riserHeights = {1: 112.0, 2: 84.0, 3: 62.0};
  static const _avatarSizes = {1: 76.0, 2: 60.0, 3: 60.0};

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(entry.medal, style: const TextStyle(fontSize: 26, height: 1.1)),
          const SizedBox(height: 8),
          UserAvatar(
            size: _avatarSizes[entry.place] ?? 60,
            colorA: entry.avatarColorA,
            colorB: entry.avatarColorB,
            bitmojiUrl: entry.bitmojiAvatarUrl,
            borderColor: Colors.white.withValues(alpha: 0.5),
            borderWidth: 3,
          ),
          const SizedBox(height: 8),
          Text(
            entry.name,
            overflow: TextOverflow.ellipsis,
            style: AppText.baloo(size: 15, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: _riserHeights[entry.place] ?? 62,
            decoration: BoxDecoration(
              color: _riserColors[entry.place] ?? Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              children: [
                Text('${entry.place}',
                    style: AppText.baloo(size: 22, height: 1)),
                Text(
                  entry.score,
                  style: AppText.nunito(
                    size: 11,
                    weight: FontWeight.w900,
                    color: AppColors.text.withValues(alpha: 0.65),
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
