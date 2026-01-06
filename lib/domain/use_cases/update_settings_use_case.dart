/// Use case for updating application settings.
///
/// Validates and persists user settings changes.
library;

import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';
import '../../core/utils/cooldown_manager.dart';

/// Business logic for updating settings.
class UpdateSettingsUseCase {
  final SettingsRepository _settingsRepository;
  final CooldownManager _cooldownManager;

  UpdateSettingsUseCase({
    required SettingsRepository settingsRepository,
    CooldownManager? cooldownManager,
  }) : _settingsRepository = settingsRepository,
       _cooldownManager = cooldownManager ?? CooldownManager.instance;

  /// Updates settings with validation.
  ///
  /// Validates:
  /// - Speed threshold must be positive
  /// - Check interval must be at least 5 seconds
  /// - Cooldown must be at least 10 seconds
  ///
  /// Throws [ArgumentError] for invalid values.
  Future<void> execute(AppSettings settings) async {
    // Validate speed threshold
    if (settings.speedThresholdMbps <= 0) {
      throw ArgumentError('Speed threshold must be positive');
    }

    // Validate check interval
    if (settings.checkIntervalSeconds < 5) {
      throw ArgumentError('Check interval must be at least 5 seconds');
    }

    // Validate cooldown
    if (settings.cooldownSeconds < 10) {
      throw ArgumentError('Cooldown must be at least 10 seconds');
    }

    // Validate phone number (basic check)
    if (settings.targetPhoneNumber.isEmpty) {
      throw ArgumentError('Phone number cannot be empty');
    }

    // Validate message
    if (settings.renewalMessage.isEmpty) {
      throw ArgumentError('Renewal message cannot be empty');
    }

    // Update cooldown manager
    _cooldownManager.setCooldown(settings.cooldownSeconds * 1000);

    // Save settings
    await _settingsRepository.saveSettings(settings);
  }

  /// Resets settings to defaults.
  Future<void> resetToDefaults() async {
    await _settingsRepository.resetToDefaults();
    _cooldownManager.setCooldown(AppSettings.defaults().cooldownSeconds * 1000);
  }
}
