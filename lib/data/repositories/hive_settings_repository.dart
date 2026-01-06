/// Hive implementation of SettingsRepository.
///
/// Persists application settings locally using Hive database.
library;

import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// Hive-based implementation of [SettingsRepository].
class HiveSettingsRepository implements SettingsRepository {
  static const String _boxName = 'app_settings';
  static const String _settingsKey = 'settings';

  Box<AppSettings>? _box;
  final StreamController<AppSettings> _settingsController =
      StreamController<AppSettings>.broadcast();

  /// Initializes the repository by opening the Hive box.
  Future<void> init() async {
    _box = await Hive.openBox<AppSettings>(_boxName);
    _emitSettings();
  }

  Box<AppSettings> get _safeBox {
    if (_box == null) {
      throw StateError(
        'HiveSettingsRepository not initialized. Call init() first.',
      );
    }
    return _box!;
  }

  void _emitSettings() {
    final settings = _safeBox.get(_settingsKey) ?? AppSettings.defaults();
    _settingsController.add(settings);
  }

  @override
  Future<AppSettings> getSettings() async {
    return _safeBox.get(_settingsKey) ?? AppSettings.defaults();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _safeBox.put(_settingsKey, settings);
    _emitSettings();
  }

  @override
  Stream<AppSettings> watchSettings() {
    return _settingsController.stream;
  }

  @override
  Future<void> resetToDefaults() async {
    await _safeBox.put(_settingsKey, AppSettings.defaults());
    _emitSettings();
  }

  /// Closes the repository and releases resources.
  Future<void> dispose() async {
    await _settingsController.close();
    await _box?.close();
  }
}
