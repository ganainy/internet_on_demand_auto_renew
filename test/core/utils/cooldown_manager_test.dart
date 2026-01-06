import 'package:flutter_test/flutter_test.dart';

import 'package:internet_on_demand_auto_renew/core/utils/cooldown_manager.dart';

void main() {
  group('CooldownManager', () {
    late CooldownManager manager;

    setUp(() {
      // Create a fresh instance for testing
      // Note: In production, we use the singleton, but for testing we need isolation
      manager = CooldownManager.instance;
      manager.reset(); // Reset state between tests
      manager.setCooldown(60000); // Reset to default cooldown
    });

    test('canSend returns true when no SMS has been sent', () {
      expect(manager.canSend, isTrue);
    });

    test('canSend returns false immediately after markSent', () {
      manager.markSent();
      expect(manager.canSend, isFalse);
    });

    test('remainingCooldown is zero when no SMS has been sent', () {
      expect(manager.remainingCooldown, Duration.zero);
    });

    test('remainingCooldown is positive after markSent', () {
      manager.markSent();
      expect(manager.remainingCooldown.inSeconds, greaterThan(0));
    });

    test('reset allows immediate sending', () {
      manager.markSent();
      expect(manager.canSend, isFalse);

      manager.reset();
      expect(manager.canSend, isTrue);
    });

    test('setCooldown updates cooldown duration', () {
      manager.setCooldown(30000); // 30 seconds
      expect(manager.cooldownMs, 30000);
    });

    test('lastSentTime is null initially', () {
      expect(manager.lastSentTime, isNull);
    });

    test('lastSentTime is set after markSent', () {
      manager.markSent();
      expect(manager.lastSentTime, isNotNull);
    });

    test('canSend returns true after cooldown elapses', () async {
      // Set a very short cooldown for testing
      manager.setCooldown(100); // 100ms
      manager.markSent();

      expect(manager.canSend, isFalse);

      // Wait for cooldown to elapse
      await Future.delayed(const Duration(milliseconds: 150));

      expect(manager.canSend, isTrue);
    });

    test('remainingCooldown decreases over time', () async {
      manager.setCooldown(1000); // 1 second
      manager.markSent();

      final initial = manager.remainingCooldown;
      await Future.delayed(const Duration(milliseconds: 200));
      final later = manager.remainingCooldown;

      expect(later.inMilliseconds, lessThan(initial.inMilliseconds));
    });
  });
}
