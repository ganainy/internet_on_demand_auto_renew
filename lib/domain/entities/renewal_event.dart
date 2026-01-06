/// Represents a data renewal event in the application.
///
/// Captures all relevant information about a renewal attempt, including
/// what triggered it, the outcome, and any associated metrics.
library;

import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'renewal_event.g.dart';

/// The source that triggered the renewal attempt.
@HiveType(typeId: 0)
enum RenewalTrigger {
  /// Triggered by detecting low internet speed.
  @HiveField(0)
  speedBased,

  /// Triggered by receiving an SMS from O2.
  @HiveField(1)
  smsBased,

  /// Triggered manually by the user pressing a button.
  @HiveField(2)
  manual,
}

/// The outcome of a renewal attempt.
@HiveType(typeId: 1)
enum EventOutcome {
  /// SMS sent successfully.
  @HiveField(0)
  success,

  /// Blocked by cooldown period.
  @HiveField(1)
  rateLimited,

  /// Required permission was denied.
  @HiveField(2)
  permissionDenied,

  /// An error occurred during the attempt.
  @HiveField(3)
  error,

  /// Informational event (e.g., speed check, SMS received).
  @HiveField(4)
  info,
}

/// Represents a single renewal event.
@HiveType(typeId: 2)
class RenewalEvent extends Equatable {
  /// Unique identifier for the event.
  @HiveField(0)
  final String id;

  /// When the event occurred.
  @HiveField(1)
  final DateTime timestamp;

  /// What triggered this event.
  @HiveField(2)
  final RenewalTrigger trigger;

  /// The result of the renewal attempt.
  @HiveField(3)
  final EventOutcome outcome;

  /// Human-readable message describing the event.
  @HiveField(4)
  final String? message;

  /// Measured speed in Mbps (only for speed-based triggers).
  @HiveField(5)
  final double? speedMbps;

  /// Speed threshold at the time of the event.
  @HiveField(6)
  final double? thresholdMbps;

  const RenewalEvent({
    required this.id,
    required this.timestamp,
    required this.trigger,
    required this.outcome,
    this.message,
    this.speedMbps,
    this.thresholdMbps,
  });

  /// Creates a success event.
  factory RenewalEvent.success({
    required String id,
    required RenewalTrigger trigger,
    String? message,
    double? speedMbps,
    double? thresholdMbps,
  }) {
    return RenewalEvent(
      id: id,
      timestamp: DateTime.now(),
      trigger: trigger,
      outcome: EventOutcome.success,
      message: message ?? 'Renewal SMS sent successfully',
      speedMbps: speedMbps,
      thresholdMbps: thresholdMbps,
    );
  }

  /// Creates a rate-limited event.
  factory RenewalEvent.rateLimited({
    required String id,
    required RenewalTrigger trigger,
    required Duration remainingCooldown,
  }) {
    return RenewalEvent(
      id: id,
      timestamp: DateTime.now(),
      trigger: trigger,
      outcome: EventOutcome.rateLimited,
      message:
          'Rate limited. Cooldown remaining: ${remainingCooldown.inSeconds}s',
    );
  }

  /// Creates an error event.
  factory RenewalEvent.error({
    required String id,
    required RenewalTrigger trigger,
    required String errorMessage,
  }) {
    return RenewalEvent(
      id: id,
      timestamp: DateTime.now(),
      trigger: trigger,
      outcome: EventOutcome.error,
      message: errorMessage,
    );
  }

  /// Creates an info event (e.g., speed check result).
  factory RenewalEvent.info({
    required String id,
    required RenewalTrigger trigger,
    required String message,
    double? speedMbps,
    double? thresholdMbps,
  }) {
    return RenewalEvent(
      id: id,
      timestamp: DateTime.now(),
      trigger: trigger,
      outcome: EventOutcome.info,
      message: message,
      speedMbps: speedMbps,
      thresholdMbps: thresholdMbps,
    );
  }

  @override
  List<Object?> get props => [
    id,
    timestamp,
    trigger,
    outcome,
    message,
    speedMbps,
    thresholdMbps,
  ];
}
