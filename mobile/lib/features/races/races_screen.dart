import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/pill_tab.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/race_card.dart';

/// Which Races tab is selected ("My races" = 0 / "Browse open" = 1).
final racesTabProvider = StateProvider<int>((ref) => 0);

class RacesScreen extends ConsumerWidget {
  const RacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(racesTabProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Row(
              children: [
                Expanded(child: Text('Races 🏁', style: AppText.baloo(size: 26))),
                PrimaryButton(
                  label: '+ Create a race',
                  onTap: () => context.go('/races/create'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                PillTab(
                  label: 'My races',
                  selected: tab == 0,
                  onTap: () => ref.read(racesTabProvider.notifier).state = 0,
                ),
                const SizedBox(width: 8),
                PillTab(
                  label: 'Browse open',
                  selected: tab == 1,
                  onTap: () => ref.read(racesTabProvider.notifier).state = 1,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (tab == 0) const _MyRacesList() else const _OpenRacesList(),
          ],
        ),
      ),
    );
  }
}

class _MyRacesList extends ConsumerWidget {
  const _MyRacesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final racesAsync = ref.watch(myRacesProvider);
    return racesAsync.when(
      loading: () => const SizedBox(height: 200, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(myRacesProvider)),
      data: (races) {
        if (races.isEmpty) {
          return _EmptyState(
            emoji: '🏁',
            message: 'No races yet — create one or browse open races to join!',
          );
        }
        return Column(
          children: [
            for (final (i, race) in races.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              RaceCard(
                race: race,
                onTap: () => context.go('/races/${race.id}'),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _OpenRacesList extends ConsumerWidget {
  const _OpenRacesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final racesAsync = ref.watch(openRacesProvider);
    return racesAsync.when(
      loading: () => const SizedBox(height: 200, child: LoadingView()),
      error: (e, _) =>
          ErrorView(error: e, onRetry: () => ref.invalidate(openRacesProvider)),
      data: (races) {
        if (races.isEmpty) {
          return _EmptyState(
            emoji: '🌍',
            message: 'No open races right now — check back soon!',
          );
        }
        return Column(
          children: [
            for (final (i, race) in races.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(
                  children: [
                    IconTile.fromHex(emoji: race.icon, hexColor: race.tileColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(race.name, style: AppText.baloo(size: 15.5)),
                          Text(
                            race.metaLabel,
                            style: AppText.nunito(
                                size: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    JoinPillButton(
                      label: 'Join',
                      doneLabel: 'Joined ✓',
                      done: race.joined,
                      onTap: () async {
                        try {
                          await ref
                              .read(openRacesProvider.notifier)
                              .join(race.id);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Could not join: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.emoji, required this.message});

  final String emoji;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppText.nunito(size: 13.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
