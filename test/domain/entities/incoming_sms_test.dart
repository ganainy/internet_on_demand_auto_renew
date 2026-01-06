import 'package:flutter_test/flutter_test.dart';

import 'package:internet_on_demand_auto_renew/domain/entities/incoming_sms.dart';
import 'package:internet_on_demand_auto_renew/core/constants/app_constants.dart';

void main() {
  group('IncomingSms', () {
    test('isFromO2 returns true for O2 number', () {
      final sms = IncomingSms(
        sender: '80112',
        body: 'Test message',
        timestamp: DateTime.now(),
      );

      expect(sms.isFromO2, isTrue);
    });

    test('isFromO2 returns false for other numbers', () {
      final sms = IncomingSms(
        sender: '+491761234567',
        body: 'Test message',
        timestamp: DateTime.now(),
      );

      expect(sms.isFromO2, isFalse);
    });

    test('isRenewalTrigger returns true for depleted data message', () {
      final sms = IncomingSms(
        sender: '80112',
        body:
            'Hallo, Du hast Dein aktiviertes Highspeed-Datenvolumen verbraucht. Ab jetzt surfst Du mit reduzierter Geschwindigkeit.',
        timestamp: DateTime.now(),
      );

      expect(sms.isRenewalTrigger, isTrue);
    });

    test('isRenewalTrigger returns true for 80% usage message', () {
      final sms = IncomingSms(
        sender: '80112',
        body:
            'Hallo, Du hast 80% Deines aktivierten Highspeed-Datenvolumens verbraucht.',
        timestamp: DateTime.now(),
      );

      expect(sms.isRenewalTrigger, isTrue);
    });

    test('isRenewalTrigger returns false for unrelated message', () {
      final sms = IncomingSms(
        sender: '80112',
        body: 'Willkommen bei O2!',
        timestamp: DateTime.now(),
      );

      expect(sms.isRenewalTrigger, isFalse);
    });

    test('isRenewalConfirmation returns true for confirmation message', () {
      final sms = IncomingSms(
        sender: '80112',
        body: 'Das Zusatzvolumen wurde erfolgreich aktiviert. Ihr o2 Team',
        timestamp: DateTime.now(),
      );

      expect(sms.isRenewalConfirmation, isTrue);
    });

    test('shouldTriggerRenewal requires both O2 sender and trigger phrase', () {
      // O2 sender with trigger phrase
      final triggerSms = IncomingSms(
        sender: '80112',
        body: 'Du hast Dein aktiviertes Highspeed-Datenvolumen verbraucht.',
        timestamp: DateTime.now(),
      );
      expect(triggerSms.shouldTriggerRenewal, isTrue);

      // Non-O2 sender with trigger phrase
      final wrongSenderSms = IncomingSms(
        sender: '+491234567890',
        body: 'Du hast Dein aktiviertes Highspeed-Datenvolumen verbraucht.',
        timestamp: DateTime.now(),
      );
      expect(wrongSenderSms.shouldTriggerRenewal, isFalse);

      // O2 sender without trigger phrase
      final wrongMessageSms = IncomingSms(
        sender: '80112',
        body: 'Some other message',
        timestamp: DateTime.now(),
      );
      expect(wrongMessageSms.shouldTriggerRenewal, isFalse);
    });

    test('equality works correctly', () {
      final time = DateTime(2024, 1, 15, 12, 0, 0);

      final sms1 = IncomingSms(sender: '80112', body: 'Test', timestamp: time);

      final sms2 = IncomingSms(sender: '80112', body: 'Test', timestamp: time);

      expect(sms1, equals(sms2));
    });
  });
}
