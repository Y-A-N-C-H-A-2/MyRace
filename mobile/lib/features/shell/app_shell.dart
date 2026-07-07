import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../core/constants.dart';
import '../../data/providers.dart';
import '../../widgets/user_avatar.dart';

/// Identity-preserving grayscale color matrix used to wash out inactive
/// tab emojis (mirrors the CSS `filter: grayscale(1)` in the prototype).
const _grayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
];

/// The 5-tab shell. Phone (<600dp): bottom tab bar. Wide (>=600dp):
/// persistent left nav rail per DESIGN_SPEC.md's "Wide layout".
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _goTab(int index) {
    navigationShell.goBranch(
      index,
      // Tapping the active tab pops back to that tab's root.
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= Breakpoints.navRail;

    if (!wide) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: _BottomTabBar(
          currentIndex: navigationShell.currentIndex,
          onTap: _goTab,
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          _NavRail(currentIndex: navigationShell.currentIndex, onTap: _goTab),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }
}

class _BottomTabBar extends StatelessWidget {
  const _BottomTabBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 8, 8, bottomInset > 0 ? bottomInset : 12),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border, width: 1.5)),
      ),
      child: Row(
        children: [
          for (final (i, tab) in AppTab.values.indexed)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onTap(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      i == currentIndex
                          ? Text(tab.icon,
                              style: const TextStyle(fontSize: 21, height: 1.1))
                          : ColorFiltered(
                              colorFilter:
                                  const ColorFilter.matrix(_grayscaleMatrix),
                              child: Opacity(
                                opacity: 0.6,
                                child: Text(tab.icon,
                                    style: const TextStyle(
                                        fontSize: 21, height: 1.1)),
                              ),
                            ),
                      const SizedBox(height: 2),
                      Text(
                        tab.label,
                        style: AppText.nunito(
                          size: 10,
                          weight: FontWeight.w900,
                          color: i == currentIndex
                              ? AppColors.primary
                              : AppColors.textMuted2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavRail extends ConsumerWidget {
  const _NavRail({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    return Container(
      width: 210,
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(right: BorderSide(color: AppColors.border, width: 1.5)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 22, 14, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 18),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: AppColors.logoGradient,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🏁', style: TextStyle(fontSize: 17, height: 1)),
                ),
                const SizedBox(width: 8),
                Text('MyRace', style: AppText.baloo(size: 20)),
              ],
            ),
          ),
          for (final (i, tab) in AppTab.values.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  decoration: BoxDecoration(
                    color: i == currentIndex
                        ? AppColors.primaryLight
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Text(tab.icon,
                          style: const TextStyle(fontSize: 15, height: 1.2)),
                      const SizedBox(width: 10),
                      Text(
                        tab.label,
                        style: AppText.nunito(
                          size: 14,
                          weight: i == currentIndex
                              ? FontWeight.w900
                              : FontWeight.w800,
                          color: i == currentIndex
                              ? AppColors.primary
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Spacer(),
          if (profile != null)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  UserAvatar(
                    size: 34,
                    colorA: profile.avatarColorA,
                    colorB: profile.avatarColorB,
                    bitmojiUrl: profile.bitmojiAvatarUrl,
                    showFace: false,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          overflow: TextOverflow.ellipsis,
                          style:
                              AppText.nunito(size: 13, weight: FontWeight.w900),
                        ),
                        Text(
                          'Lv ${profile.level} · 🔥 ${profile.streakDays}',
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
              ),
            ),
        ],
      ),
    );
  }
}
