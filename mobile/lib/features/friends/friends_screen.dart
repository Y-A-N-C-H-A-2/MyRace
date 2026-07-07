import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/providers.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';

final friendsSearchProvider = StateProvider<String>((ref) => '');

class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(friendGroupsProvider);
    final suggestedAsync = ref.watch(suggestedFriendsProvider);
    final query = ref.watch(friendsSearchProvider).trim().toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Text('Friends 👥', style: AppText.baloo(size: 26)),
            const SizedBox(height: 14),
            // Search bar.
            Container(
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(999),
                boxShadow: AppColors.rowShadow,
              ),
              child: TextField(
                onChanged: (value) =>
                    ref.read(friendsSearchProvider.notifier).state = value,
                style: AppText.nunito(size: 14, weight: FontWeight.w700),
                decoration: InputDecoration(
                  hintText: '🔍 Search people or groups…',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 13),
                  hintStyle: AppText.nunito(
                      size: 14,
                      weight: FontWeight.w700,
                      color: AppColors.textMuted2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Your groups', style: AppText.baloo(size: 17)),
            const SizedBox(height: 9),
            groupsAsync.when(
              loading: () => const SizedBox(height: 120, child: LoadingView()),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(friendGroupsProvider),
              ),
              data: (groups) {
                final visible = query.isEmpty
                    ? groups
                    : groups
                        .where((g) => g.name.toLowerCase().contains(query))
                        .toList();
                return Column(
                  children: [
                    for (final (i, group) in visible.indexed) ...[
                      if (i > 0) const SizedBox(height: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 13),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: AppColors.rowShadow,
                        ),
                        child: Row(
                          children: [
                            IconTile.fromHex(
                              emoji: group.icon,
                              hexColor: group.tileColor,
                              size: 42,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(group.name,
                                      style: AppText.nunito(
                                          size: 14.5,
                                          weight: FontWeight.w800)),
                                  Text(
                                    group.memberCountLabel,
                                    style: AppText.nunito(
                                        size: 11.5,
                                        color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              group.badge,
                              style: AppText.nunito(
                                size: 12.5,
                                weight: FontWeight.w900,
                                color: AppColors.purple,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 14),
            Text('Suggested', style: AppText.baloo(size: 17)),
            const SizedBox(height: 9),
            suggestedAsync.when(
              loading: () => const SizedBox(height: 120, child: LoadingView()),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(suggestedFriendsProvider),
              ),
              data: (people) {
                final visible = query.isEmpty
                    ? people
                    : people
                        .where((p) => p.name.toLowerCase().contains(query))
                        .toList();
                return Column(
                  children: [
                    for (final (i, person) in visible.indexed) ...[
                      if (i > 0) const SizedBox(height: 9),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: AppColors.rowShadow,
                        ),
                        child: Row(
                          children: [
                            UserAvatar(
                              size: 40,
                              colorA: person.avatarColorA,
                              colorB: person.avatarColorB,
                              bitmojiUrl: person.bitmojiAvatarUrl,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(person.name,
                                      style: AppText.nunito(
                                          size: 14.5,
                                          weight: FontWeight.w800)),
                                  Text(
                                    person.meta,
                                    style: AppText.nunito(
                                        size: 11.5,
                                        color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            JoinPillButton(
                              label: '+ Add',
                              doneLabel: 'Added ✓',
                              done: person.added,
                              onTap: () async {
                                try {
                                  await ref
                                      .read(suggestedFriendsProvider.notifier)
                                      .add(person.id);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content:
                                              Text('Could not add: $e')),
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
            ),
          ],
        ),
      ),
    );
  }
}
