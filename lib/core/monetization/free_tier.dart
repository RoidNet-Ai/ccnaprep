import 'dart:math';

import '../config/app_config.dart';
import '../models/question.dart';
import '../state/app_state.dart';

/// Free-tier rule (owner rule, same as the rest of the fleet): 35 percent of
/// every section is free, capped at 100 open questions per section, whichever
/// comes first. A rewarded ad opens [AppConfig.rewardedUnlockPerSection] more
/// in that section, stackable up to the section size. Pro opens everything.
class FreeTier {
  FreeTier._();

  /// How many questions of a section of [total] are free before rewarded
  /// unlocks.
  static int freeCount(int total) {
    if (total <= 0) return 0;
    final byFraction = (total * AppConfig.freeFractionPerSection).floor();
    return min(byFraction, AppConfig.freeCapPerSection);
  }

  /// How many are open now: free plus what the user unlocked, never more than
  /// the section holds.
  static int openCount(int total, int rewardedExtra, bool pro) {
    if (pro) return total;
    if (total <= 0) return 0;
    return min(total, freeCount(total) + rewardedExtra);
  }

  /// The open part of a section, in the order the bank was loaded.
  static List<T> open<T>(
    List<T> bank,
    int rewardedExtra,
    bool pro,
  ) {
    final n = openCount(bank.length, rewardedExtra, pro);
    if (n >= bank.length) return bank;
    return bank.take(n).toList();
  }

  /// The open part of one section for this user.
  static List<Question> openFor(
    List<Question> bank,
    String categoryId,
    ProgressData progress,
    bool pro,
  ) =>
      open(bank, progress.rewardedFor(categoryId), pro);

  /// True when the question at [index] is behind the free limit.
  static bool locked(int index, int total, int rewardedExtra, bool pro) =>
      index >= openCount(total, rewardedExtra, pro);
}
