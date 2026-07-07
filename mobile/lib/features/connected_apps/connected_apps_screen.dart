import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/app_text.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/primary_button.dart';

class ConnectedAppsScreen extends ConsumerWidget {
  const ConnectedAppsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appsAsync = ref.watch(connectedAppsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Row(
              children: [
                AppBackButton(onTap: () => context.pop()),
                const SizedBox(width: 12),
                Text('Connected apps', style: AppText.baloo(size: 24)),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Your activity syncs automatically — no manual logging. Steps, workouts and more flow straight into your races.',
              style: AppText.nunito(
                size: 13.5,
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 14),
            appsAsync.when(
              loading: () => const SizedBox(height: 200, child: LoadingView()),
              error: (e, _) => ErrorView(
                error: e,
                onRetry: () => ref.invalidate(connectedAppsProvider),
              ),
              data: (apps) => Column(
                children: [
                  for (final (i, app) in apps.indexed) ...[
                    if (i > 0) const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: AppColors.rowShadow,
                      ),
                      child: Row(
                        children: [
                          IconTile.fromHex(
                              emoji: app.icon, hexColor: app.tileColor),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(app.name,
                                    style: AppText.nunito(
                                        size: 14.5, weight: FontWeight.w800)),
                                Text(
                                  app.meta,
                                  style: AppText.nunito(
                                      size: 11.5, color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (app.id == 'snapchat')
                            JoinPillButton(
                              label: app.connected ? 'Unlink' : 'Connect',
                              doneLabel: '',
                              done: false,
                              onTap: () => _onSnapchatTap(
                                  context, ref, connected: app.connected),
                            )
                          else if (!app.toggleable)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 9),
                              decoration: BoxDecoration(
                                color: AppColors.successLight,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Connected ✓',
                                style: AppText.baloo(
                                    size: 13, color: AppColors.success),
                              ),
                            )
                          else
                            JoinPillButton(
                              label: 'Connect',
                              doneLabel: 'Connected ✓',
                              done: app.connected,
                              onTap: () async {
                                try {
                                  await ref
                                      .read(connectedAppsProvider.notifier)
                                      .toggle(app.id);
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              'Could not update: $e')),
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
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.purpleLight,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How syncing works',
                    style: AppText.nunito(
                      size: 13,
                      weight: FontWeight.w900,
                      color: AppColors.purple,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '👟 Steps → Apple Health / Google Fit · 💪 Gym sessions → Strava & workouts · 📖 Pages → quick-log in one tap',
                    style: AppText.nunito(
                      size: 12.5,
                      color: AppColors.purpleLightText,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSnapchatTap(
    BuildContext context,
    WidgetRef ref, {
    required bool connected,
  }) async {
    final controller = ref.read(snapchatConnectControllerProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (connected) {
        await controller.disconnect();
        messenger.showSnackBar(
          const SnackBar(content: Text('Bitmoji unlinked — back to your blob')),
        );
      } else {
        await controller.connect();
        messenger.showSnackBar(
          const SnackBar(content: Text('Bitmoji connected 🎉')),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }
}
