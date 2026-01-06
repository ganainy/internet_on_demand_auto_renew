/// Custom failure classes for structured error handling.
///
/// These failures follow the Failure pattern for functional error handling,
/// providing specific failure types for different error scenarios.
library;

import 'package:equatable/equatable.dart';

/// Base class for all failures in the application.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Failure when SMS permission is not granted.
class SmsPermissionFailure extends Failure {
  const SmsPermissionFailure({
    super.message = 'SMS permission not granted',
    super.code = 'SMS_PERMISSION_DENIED',
  });
}

/// Failure when sending SMS fails.
class SmsSendFailure extends Failure {
  const SmsSendFailure({
    required super.message,
    super.code = 'SMS_SEND_FAILED',
  });
}

/// Failure when network is not available.
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection available',
    super.code = 'NETWORK_UNAVAILABLE',
  });
}

/// Failure when speed measurement fails.
class SpeedMeasurementFailure extends Failure {
  const SpeedMeasurementFailure({
    required super.message,
    super.code = 'SPEED_MEASUREMENT_FAILED',
  });
}

/// Failure when action is blocked by cooldown.
class CooldownFailure extends Failure {
  final Duration remainingTime;

  const CooldownFailure({
    required this.remainingTime,
    super.message = 'Action blocked by cooldown',
    super.code = 'COOLDOWN_ACTIVE',
  });

  @override
  List<Object?> get props => [message, code, remainingTime];
}

/// Failure when storage operation fails.
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code = 'STORAGE_FAILED'});
}

/// Failure for platform-specific errors.
class PlatformFailure extends Failure {
  const PlatformFailure({
    required super.message,
    super.code = 'PLATFORM_ERROR',
  });
}
