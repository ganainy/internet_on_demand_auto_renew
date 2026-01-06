/// Android implementation of SmsService using Platform Channels.
///
/// Communicates with native Android code for SMS operations.
library;

import 'dart:async';

import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/incoming_sms.dart';
import '../../domain/services/sms_service.dart';

/// Android platform implementation of [SmsService].
class AndroidSmsService implements SmsService {
  static const MethodChannel _methodChannel = MethodChannel(kSmsMethodChannel);
  static const EventChannel _eventChannel = EventChannel(kSmsEventChannel);

  StreamController<IncomingSms>? _smsController;
  StreamSubscription<dynamic>? _eventSubscription;

  /// Initializes the service and starts listening for incoming SMS.
  void init() {
    _smsController = StreamController<IncomingSms>.broadcast();
    _startListening();
  }

  void _startListening() {
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event is Map) {
          final sms = IncomingSms(
            sender: event['sender'] as String? ?? '',
            body: event['body'] as String? ?? '',
            timestamp: DateTime.fromMillisecondsSinceEpoch(
              event['timestamp'] as int? ??
                  DateTime.now().millisecondsSinceEpoch,
            ),
          );
          _smsController?.add(sms);
        }
      },
      onError: (dynamic error) {
        // Log error but don't crash
        print('SMS EventChannel error: $error');
      },
    );
  }

  @override
  Future<SmsSendResult> sendSms(String phoneNumber, String message) async {
    try {
      final result = await _methodChannel.invokeMethod<String>('sendSms', {
        'phoneNumber': phoneNumber,
        'message': message,
      });

      switch (result) {
        case 'success':
          return SmsSendResult.success;
        case 'permission_denied':
          return SmsSendResult.permissionDenied;
        case 'invalid_number':
          return SmsSendResult.invalidNumber;
        default:
          return SmsSendResult.error;
      }
    } on PlatformException catch (e) {
      print('Failed to send SMS: ${e.message}');
      if (e.code == 'PERMISSION_DENIED') {
        return SmsSendResult.permissionDenied;
      }
      return SmsSendResult.error;
    }
  }

  @override
  Stream<IncomingSms> get incomingSmsStream {
    if (_smsController == null) {
      throw StateError('AndroidSmsService not initialized. Call init() first.');
    }
    return _smsController!.stream;
  }

  @override
  Future<bool> hasPermission() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>('hasPermission');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        'requestPermission',
      );
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> isSupported() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>('isSupported');
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _smsController?.close();
    _smsController = null;
  }
}
