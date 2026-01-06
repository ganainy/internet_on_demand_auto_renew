/// Abstract service interface for SMS operations.
///
/// Defines the contract for sending and receiving SMS messages.
/// Platform-specific implementations handle native Android functionality.
library;

import '../entities/incoming_sms.dart';

/// Result of an SMS send operation.
enum SmsSendResult {
  /// SMS sent successfully.
  success,

  /// Permission to send SMS was denied.
  permissionDenied,

  /// Invalid phone number provided.
  invalidNumber,

  /// General error occurred.
  error,
}

/// Abstract service for SMS operations.
abstract class SmsService {
  /// Sends an SMS message.
  ///
  /// Returns [SmsSendResult] indicating the outcome.
  Future<SmsSendResult> sendSms(String phoneNumber, String message);

  /// Stream of incoming SMS messages.
  ///
  /// Only includes messages that pass through the BroadcastReceiver.
  Stream<IncomingSms> get incomingSmsStream;

  /// Checks if SMS permissions are granted.
  Future<bool> hasPermission();

  /// Requests SMS permissions from the user.
  ///
  /// Returns true if all required permissions are granted.
  Future<bool> requestPermission();

  /// Checks if this device supports SMS functionality.
  Future<bool> isSupported();

  /// Disposes of resources and closes streams.
  void dispose();
}
