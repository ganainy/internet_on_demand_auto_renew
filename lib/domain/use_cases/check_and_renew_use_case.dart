/// Use case for checking conditions and triggering renewal.
///
/// This is the core business logic that determines whether to send
/// a renewal SMS based on speed measurements or incoming SMS triggers.
library;

import 'package:uuid/uuid.dart';

import '../../core/utils/cooldown_manager.dart';
import '../entities/renewal_event.dart';
import '../entities/app_settings.dart';
import '../repositories/renewal_repository.dart';
import '../repositories/settings_repository.dart';
import '../services/sms_service.dart';

/// Business logic for checking conditions and triggering renewal.
class CheckAndRenewUseCase {
  final RenewalRepository _renewalRepository;
  final SettingsRepository _settingsRepository;
  final SmsService _smsService;
  final CooldownManager _cooldownManager;
  final Uuid _uuid;

  CheckAndRenewUseCase({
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

  /// Executes the renewal check and sends SMS if conditions are met.
  ///
  /// [trigger] - What initiated this check
  /// [currentSpeedMbps] - Current measured speed (for speed-based triggers)
  ///
  /// Returns the resulting [RenewalEvent].
  Future<RenewalEvent> execute({
    required RenewalTrigger trigger,
    double? currentSpeedMbps,
  }) async {
    final settings = await _settingsRepository.getSettings();
    final eventId = _uuid.v4();

    // Check if app is enabled
    if (!settings.isAppEnabled) {
      final event = RenewalEvent.info(
        id: eventId,
        trigger: trigger,
        message: 'App is disabled',
      );
      await _renewalRepository.saveEvent(event);
      return event;
    }

    // Check if the specific trigger type is enabled
    if (trigger == RenewalTrigger.speedBased && !settings.isSpeedBasedEnabled) {
      final event = RenewalEvent.info(
        id: eventId,
        trigger: trigger,
        message: 'Speed-based renewal is disabled',
        speedMbps: currentSpeedMbps,
        thresholdMbps: settings.speedThresholdMbps,
      );
      await _renewalRepository.saveEvent(event);
      return event;
    }

    if (trigger == RenewalTrigger.smsBased && !settings.isSmsBasedEnabled) {
      final event = RenewalEvent.info(
        id: eventId,
        trigger: trigger,
        message: 'SMS-based renewal is disabled',
      );
      await _renewalRepository.saveEvent(event);
      return event;
    }

    // For speed-based triggers, check if speed is below threshold
    if (trigger == RenewalTrigger.speedBased && currentSpeedMbps != null) {
      if (currentSpeedMbps >= settings.speedThresholdMbps) {
        final event = RenewalEvent.info(
          id: eventId,
          trigger: trigger,
          message: 'Speed is above threshold',
          speedMbps: currentSpeedMbps,
          thresholdMbps: settings.speedThresholdMbps,
        );
        await _renewalRepository.saveEvent(event);
        return event;
      }
    }

    // Check cooldown
    if (!_cooldownManager.canSend) {
      final event = RenewalEvent.rateLimited(
        id: eventId,
        trigger: trigger,
        remainingCooldown: _cooldownManager.remainingCooldown,
      );
      await _renewalRepository.saveEvent(event);
      return event;
    }

    // Check SMS permission
    if (!await _smsService.hasPermission()) {
      final event = RenewalEvent(
        id: eventId,
        timestamp: DateTime.now(),
        trigger: trigger,
        outcome: EventOutcome.permissionDenied,
        message: 'SMS permission not granted',
        speedMbps: currentSpeedMbps,
        thresholdMbps: settings.speedThresholdMbps,
      );
      await _renewalRepository.saveEvent(event);
      return event;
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
        trigger: trigger,
        message:
            'Sent "${settings.renewalMessage}" to ${settings.targetPhoneNumber}',
        speedMbps: currentSpeedMbps,
        thresholdMbps: settings.speedThresholdMbps,
      );
    } else {
      event = RenewalEvent.error(
        id: eventId,
        trigger: trigger,
        errorMessage: 'Failed to send SMS: $result',
      );
    }

    await _renewalRepository.saveEvent(event);
    return event;
  }
}
