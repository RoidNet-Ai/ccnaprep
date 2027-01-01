import 'package:flutter_test/flutter_test.dart';

import 'package:ccnaprep/core/config/app_config.dart';
import 'package:ccnaprep/core/monetization/free_tier.dart';

void main() {
  test('free tier is 35 percent of a section, capped at 100', () {
    expect(FreeTier.freeCount(0), 0);
    expect(FreeTier.freeCount(10), 3);
    expect(FreeTier.freeCount(100), 35);
    expect(FreeTier.freeCount(400), AppConfig.freeCapPerSection);
    expect(FreeTier.freeCount(1000), AppConfig.freeCapPerSection);
    for (final total in [10, 145, 152, 159, 600]) {
      expect(FreeTier.freeCount(total), lessThanOrEqualTo(total));
    }
  });

  test('rewarded unlocks stack and stop at the section size', () {
    expect(FreeTier.openCount(100, 0, false), 35);
    expect(FreeTier.openCount(100, 10, false), 45);
    expect(FreeTier.openCount(100, 200, false), 100);
    expect(FreeTier.openCount(100, 0, true), 100);
  });

  test('open list never exceeds the bank and pro opens everything', () {
    final bank = List.generate(200, (i) => i);
    final free = FreeTier.open(bank, 0, false);
    expect(free.length, AppConfig.freeCapPerSection);
    expect(FreeTier.open(bank, 10, false).length, AppConfig.freeCapPerSection);
    expect(FreeTier.open(bank, 0, true).length, 200);
  });

  test('locked reports the free boundary', () {
    expect(FreeTier.locked(0, 100, 0, false), isFalse);
    expect(FreeTier.locked(34, 100, 0, false), isFalse);
    expect(FreeTier.locked(35, 100, 0, false), isTrue);
    expect(FreeTier.locked(199, 100, 0, true), isFalse);
  });
}
