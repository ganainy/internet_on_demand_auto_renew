/// Abstract service interface for internet speed measurement.
///
/// Defines the contract for measuring download speed and managing
/// periodic speed checks.
library;

import '../entities/speed_measurement.dart';

/// Abstract service for speed measurement operations.
abstract class SpeedService {
  /// Performs a single speed measurement.
  ///
  /// Downloads a test file and calculates the download speed.
  Future<SpeedMeasurement> measureSpeed();

  /// Starts periodic speed checking at the given interval.
  ///
  /// Speed measurements are emitted through [speedStream].
  Future<void> startPeriodicChecking(Duration interval);

  /// Stops periodic speed checking.
  Future<void> stopPeriodicChecking();

  /// Returns true if periodic checking is currently active.
  bool get isPeriodicCheckingActive;

  /// Stream of speed measurements from periodic checks.
  Stream<SpeedMeasurement> get speedStream;

  /// Returns the most recent speed measurement.
  SpeedMeasurement? get lastMeasurement;

  /// Checks if network connectivity is available.
  Future<bool> isNetworkAvailable();

  /// Disposes of resources and stops any active checking.
  void dispose();
}
