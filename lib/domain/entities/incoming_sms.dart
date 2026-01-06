/// Represents an incoming SMS message.
///
/// Used for receiving and processing SMS messages from O2 for auto-renewal.
library;

import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

/// Represents an incoming SMS message.
class IncomingSms extends Equatable {
  /// The sender's phone number or short code.
  final String sender;

  /// The message body content.
  final String body;

  /// When the message was received.
  final DateTime timestamp;

  const IncomingSms({
    required this.sender,
    required this.body,
    required this.timestamp,
  });

  /// Checks if this SMS is from the O2 service number.
  bool get isFromO2 => sender.contains(kDefaultPhoneNumber);

  /// Checks if this SMS contains a renewal trigger phrase.
  bool get isRenewalTrigger {
    final lowerBody = body.toLowerCase();
    return kRenewalTriggerPhrases.any(
      (phrase) => lowerBody.contains(phrase.toLowerCase()),
    );
  }

  /// Checks if this SMS is a renewal confirmation.
  bool get isRenewalConfirmation {
    final lowerBody = body.toLowerCase();
    return kRenewalConfirmationPhrases.any(
      (phrase) => lowerBody.contains(phrase.toLowerCase()),
    );
  }

  /// Checks if this SMS should trigger an automatic renewal response.
  bool get shouldTriggerRenewal => isFromO2 && isRenewalTrigger;

  @override
  List<Object?> get props => [sender, body, timestamp];
}
