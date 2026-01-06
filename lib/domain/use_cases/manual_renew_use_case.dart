/// Use case for manual renewal triggered by user.
///
/// Allows users to manually trigger a renewal SMS, bypassing all automatic
/// checks (app-enabled, speed threshold, cooldown). Only SMS permission is
/// verified. This matches the Kotlin reference behavior where manual sends
/// always go through immediately.
library;

import 'package:uuid/uuid.dart';

import '../../core/utils/cooldown_manager.dart';
import '../entities/renewal_event.dart';
import '../repositories/renewal_repository.dart';
import '../repositories/settings_repository.dart';
import '../services/sms_service.dart';

/// Business logic for manual renewal.
class ManualRenewUseCase {
  final RenewalRepository _renewalRepository;
  final SettingsRepository _settingsRepository;
  final SmsService _smsService;
  final CooldownManager _cooldownManager;
  final Uuid _uuid;

  ManualRenewUseCase({
    required RenewalRepository renewalRepository,
    required SettingsRepository settingsRepository,
    required SmsService smsService,
    CooldownManager? cooldownManager,
    Uuid? uuid,
  }) : _renewalRepository = renewalRepository,
       _settingsRepository = settingsRepository,
       _smsService = smsService,
       _cooldownManager = cooldownManager ?? CooldownManager.instance,
       _uuid = uuid ?? const Uuid();

  /// Executes manual renewal, bypassing all automatic checks.
  ///
  /// Only verifies SMS permissions before sending.
  /// Cooldown is marked after successful send.
  ///
  /// Returns the resulting [RenewalEvent].
  Future<RenewalEvent> execute() async {
    final settings = await _settingsRepository.getSettings();
    final eventId = _uuid.v4();

    // Note: Manual renewal bypasses the app-enabled check to match Kotlin behavior.
    // The user explicitly requested a manual send, so we honor it.
    // Cooldown is also bypassed for manual sends (matching Kotlin reference code).

    // Check SMS permission - request if not granted
    if (!await _smsService.hasPermission()) {
      // Try to request permission
      final granted = await _smsService.requestPermission();
      if (!granted) {
        final event = RenewalEvent(
          id: eventId,
          timestamp: DateTime.now(),
          trigger: RenewalTrigger.manual,
          outcome: EventOutcome.permissionDenied,
          message: 'SMS permission not granted',
        );
        await _renewalRepository.saveEvent(event);
        return event;
      }
    }

    // Send the SMS
    final result = await _smsService.sendSms(
      settings.targetPhoneNumber,
      settings.renewalMessage,
    );

    RenewalEvent event;
    if (result == SmsSendResult.success) {
      _cooldownManager.markSent();
      event = RenewalEvent.success(
        id: eventId,
        trigger: RenewalTrigger.manual,
        message:
            'Manually sent "${settings.renewalMessage}" to ${settings.targetPhoneNumber}',
      );
    } else {
      event = RenewalEvent.error(
        id: eventId,
        trigger: RenewalTrigger.manual,
        errorMessage: 'Failed to send SMS: $result',
      );
    }

    await _renewalRepository.saveEvent(event);
    return event;
  }
}
