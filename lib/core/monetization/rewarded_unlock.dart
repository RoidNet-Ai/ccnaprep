import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_service.dart';
import '../config/app_config.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';

/// Offers the rewarded view that opens ten more questions in one section.
/// The user is asked first, nothing plays on its own, and a missing ad only
/// shows a short note. Everything read from the context happens before the
/// dialog awaits, so nothing is used across an async gap.
Future<void> offerRewardedUnlock(
  BuildContext context,
  WidgetRef ref,
  String categoryId,
) async {
  final n = '${AppConfig.rewardedUnlockPerSection}';
  final title = context.tr('rewardedTitle');
  final body = context.tr('rewardedExamBody', {'n': n});
  final watch = context.tr('rewardedWatch');
  final notNow = context.tr('rewardedNotNow');
  final done = context.tr('unlockDone', {'n': n});
  final failed = context.tr('unlockFailed');
  final messenger = ScaffoldMessenger.of(context);

  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(notNow),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(watch),
        ),
      ],
    ),
  );
  if (go != true) return;

  if (!AdService.rewardedReady) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
    return;
  }
  AdService.showRewarded(
    onReward: () async {
      await ref.read(progressProvider.notifier).addRewardedUnlock(categoryId);
      messenger.showSnackBar(SnackBar(content: Text(done)));
    },
    onFailed: () => messenger.showSnackBar(SnackBar(content: Text(failed))),
  );
}
