/// User-configurable application settings.
///
/// Controls both speed-based and SMS-based renewal strategies,
/// along with timing and messaging configuration.
library;

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

import '../../core/constants/app_constants.dart';

part 'app_settings.g.dart';

/// Application settings controlling renewal behavior.
@HiveType(typeId: 3)
class AppSettings extends Equatable {
  /// Master switch to enable/disable all auto-renewal functionality.
  @HiveField(0)
  final bool isAppEnabled;

  /// Enable speed-based renewal (proactive monitoring).
  @HiveField(1)
  final bool isSpeedBasedEnabled;

  /// Enable SMS-based renewal (reactive to O2 messages).
  @HiveField(2)
  final bool isSmsBasedEnabled;

  /// Speed threshold in Mbps below which renewal is triggered.
  @HiveField(3)
  final double speedThresholdMbps;

  /// Interval between speed checks in seconds.
  @HiveField(4)
  final int checkIntervalSeconds;

  /// Cooldown period between SMS sends in seconds.
  @HiveField(5)
  final int cooldownSeconds;

  /// Phone number to send renewal SMS to.
  @HiveField(6)
  final String targetPhoneNumber;

  /// Message to send for renewal.
  @HiveField(7)
  final String renewalMessage;

  const AppSettings({
    this.isAppEnabled = true,
    this.isSpeedBasedEnabled = true,
    this.isSmsBasedEnabled = true,
    this.speedThresholdMbps = kDefaultSpeedThresholdMbps,
    this.checkIntervalSeconds = kDefaultCheckIntervalSeconds,
    this.cooldownSeconds = kDefaultCooldownMs ~/ 1000,
    this.targetPhoneNumber = kDefaultPhoneNumber,
    this.renewalMessage = kDefaultRenewalMessage,
  });

  /// Creates default settings.
  factory AppSettings.defaults() => const AppSettings();

  /// Creates a copy with optional field overrides.
  AppSettings copyWith({
    bool? isAppEnabled,
    bool? isSpeedBasedEnabled,
    bool? isSmsBasedEnabled,
    double? speedThresholdMbps,
    int? checkIntervalSeconds,
    int? cooldownSeconds,
    String? targetPhoneNumber,
    String? renewalMessage,
  }) {
    return AppSettings(
      isAppEnabled: isAppEnabled ?? this.isAppEnabled,
      isSpeedBasedEnabled: isSpeedBasedEnabled ?? this.isSpeedBasedEnabled,
      isSmsBasedEnabled: isSmsBasedEnabled ?? this.isSmsBasedEnabled,
      speedThresholdMbps: speedThresholdMbps ?? this.speedThresholdMbps,
      checkIntervalSeconds: checkIntervalSeconds ?? this.checkIntervalSeconds,
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
      targetPhoneNumber: targetPhoneNumber ?? this.targetPhoneNumber,
      renewalMessage: renewalMessage ?? this.renewalMessage,
    );
  }

  /// Cooldown duration as a Duration object.
  Duration get cooldownDuration => Duration(seconds: cooldownSeconds);

  /// Check interval as a Duration object.
  Duration get checkInterval => Duration(seconds: checkIntervalSeconds);

  @override
  List<Object?> get props => [
    isAppEnabled,
    isSpeedBasedEnabled,
    isSmsBasedEnabled,
    speedThresholdMbps,
    checkIntervalSeconds,
    cooldownSeconds,
    targetPhoneNumber,
    renewalMessage,
  ];
}
