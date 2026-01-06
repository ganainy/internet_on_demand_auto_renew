/// Repository interface for managing application settings.
///
/// Defines the contract for persisting and retrieving user settings.
library;

import '../entities/app_settings.dart';

/// Abstract repository for settings persistence.
abstract class SettingsRepository {
  /// Retrieves the current settings.
  /// Returns default settings if none are saved.
  Future<AppSettings> getSettings();

  /// Saves the settings.
  Future<void> saveSettings(AppSettings settings);

  /// Returns a stream of settings for reactive UI updates.
  Stream<AppSettings> watchSettings();

  /// Resets settings to defaults.
  Future<void> resetToDefaults();
}
