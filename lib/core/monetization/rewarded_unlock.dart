import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_service.dart';
import '../config/app_config.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';

/// Offers the rewarded view that opens ten more questions in one section.
/// The user is asked first, nothing plays on its own, and a missing ad only
/// shows a short note.
Future<void> offerRewardedUnlock(
  BuildContext context,
  WidgetRef ref,
  String categoryId,
) async {
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(context.tr('rewardedTitle')),
      content: Text(context.tr('rewardedExamBody', {
        'n': '${AppConfig.rewardedUnlockPerSection}',
      })),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(context.tr('rewardedNotNow')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(context.tr('rewardedWatch')),
        ),
      ],
    ),
  );
  if (go != true || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  if (!AdService.rewardedReady) {
    messenger.showSnackBar(SnackBar(content: Text(context.tr('unlockFailed'))));
    return;
  }
  AdService.showRewarded(
    onReward: () async {
      await ref.read(progressProvider.notifier).addRewardedUnlock(categoryId);
      messenger.showSnackBar(
        SnackBar(
          content: Text(context.tr('unlockDone', {
            'n': '${AppConfig.rewardedUnlockPerSection}',
          })),
        ),
      );
    },
    onFailed: () {
      messenger.showSnackBar(
        SnackBar(content: Text(context.tr('unlockFailed'))),
      );
    },
  );
}
