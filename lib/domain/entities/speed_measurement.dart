/// Represents a single speed measurement result.
///
/// Captures the measured download speed and associated metadata.
library;

import 'package:equatable/equatable.dart';

/// Result of a download speed measurement.
class SpeedMeasurement extends Equatable {
  /// Measured download speed in Megabits per second.
  final double speedMbps;

  /// When the measurement was taken.
  final DateTime timestamp;

  /// Whether the measurement completed successfully.
  final bool isSuccessful;

  /// Error message if measurement failed.
  final String? error;

  /// Duration of the speed test.
  final Duration? testDuration;

  /// Bytes downloaded during the test.
  final int? bytesDownloaded;

  const SpeedMeasurement({
    required this.speedMbps,
    required this.timestamp,
    this.isSuccessful = true,
    this.error,
    this.testDuration,
    this.bytesDownloaded,
  });

  /// Creates a successful measurement.
  factory SpeedMeasurement.success({
    required double speedMbps,
    Duration? testDuration,
    int? bytesDownloaded,
  }) {
    return SpeedMeasurement(
      speedMbps: speedMbps,
      timestamp: DateTime.now(),
      isSuccessful: true,
      testDuration: testDuration,
      bytesDownloaded: bytesDownloaded,
    );
  }

  /// Creates a failed measurement.
  factory SpeedMeasurement.failure({required String error}) {
    return SpeedMeasurement(
      speedMbps: 0.0,
      timestamp: DateTime.now(),
      isSuccessful: false,
      error: error,
    );
  }

  /// Checks if speed is below the given threshold.
  bool isBelowThreshold(double thresholdMbps) {
    return isSuccessful && speedMbps < thresholdMbps;
  }

  /// Formats speed as a human-readable string.
  String get formattedSpeed {
    if (!isSuccessful) return 'Error';
    return '${speedMbps.toStringAsFixed(2)} Mbps';
  }

  @override
  List<Object?> get props => [
    speedMbps,
    timestamp,
    isSuccessful,
    error,
    testDuration,
    bytesDownloaded,
  ];
}
