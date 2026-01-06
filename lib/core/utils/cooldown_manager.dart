/// Manages cooldown logic for rate-limiting SMS sends.
///
/// This utility ensures that SMS messages are not sent more frequently
/// than the configured cooldown period, preventing abuse and respecting
/// carrier rate limits.
library;

import '../constants/app_constants.dart';

/// Singleton manager for tracking and enforcing cooldown periods.
class CooldownManager {
  CooldownManager._internal();
  static final CooldownManager _instance = CooldownManager._internal();
  static CooldownManager get instance => _instance;

  /// Timestamp of the last SMS sent.
  DateTime? _lastSentTime;

  /// Cooldown duration in milliseconds.
  int _cooldownMs = kDefaultCooldownMs;

  /// Updates the cooldown duration.
  void setCooldown(int milliseconds) {
    _cooldownMs = milliseconds;
  }

  /// Returns the current cooldown duration.
  int get cooldownMs => _cooldownMs;

  /// Checks if a new SMS can be sent (cooldown has elapsed).
  bool get canSend {
    if (_lastSentTime == null) return true;
    return DateTime.now().difference(_lastSentTime!).inMilliseconds >=
        _cooldownMs;
  }

  /// Returns remaining cooldown time, or Duration.zero if cooldown has elapsed.
  Duration get remainingCooldown {
    if (_lastSentTime == null) return Duration.zero;
    final elapsed = DateTime.now().difference(_lastSentTime!);
    final remaining = Duration(milliseconds: _cooldownMs) - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Marks the current time as the last SMS sent time.
  /// Call this after successfully sending an SMS.
  void markSent() {
    _lastSentTime = DateTime.now();
  }

  /// Resets the cooldown (allows immediate send).
  void reset() {
    _lastSentTime = null;
  }

  /// Returns the timestamp of the last sent SMS, if any.
  DateTime? get lastSentTime => _lastSentTime;
}
