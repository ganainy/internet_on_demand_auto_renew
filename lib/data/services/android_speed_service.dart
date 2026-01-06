/// Android implementation of SpeedService using Platform Channels.
///
/// Measures download speed by downloading a test file from Cloudflare.
/// Can also delegate to a native foreground service for background monitoring.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/speed_measurement.dart';
import '../../domain/services/speed_service.dart';

/// Android platform implementation of [SpeedService].
///
/// This implementation performs speed tests directly in Dart for better
/// cross-platform compatibility, but can delegate to native code for
/// background monitoring.
class AndroidSpeedService implements SpeedService {
  static const MethodChannel _methodChannel = MethodChannel(
    kSpeedMethodChannel,
  );
  static const EventChannel _eventChannel = EventChannel(kSpeedEventChannel);

  final StreamController<SpeedMeasurement> _speedController =
      StreamController<SpeedMeasurement>.broadcast();

  StreamSubscription<dynamic>? _eventSubscription;
  Timer? _periodicTimer;
  bool _isPeriodicCheckingActive = false;
  SpeedMeasurement? _lastMeasurement;

  /// Initializes the service.
  void init() {
    _startListeningToNativeEvents();
  }

  void _startListeningToNativeEvents() {
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event is Map) {
          final measurement = SpeedMeasurement(
            speedMbps: (event['speedMbps'] as num?)?.toDouble() ?? 0.0,
            timestamp: DateTime.fromMillisecondsSinceEpoch(
              event['timestamp'] as int? ??
                  DateTime.now().millisecondsSinceEpoch,
            ),
            isSuccessful: event['isSuccessful'] as bool? ?? true,
            error: event['error'] as String?,
          );
          _lastMeasurement = measurement;
          _speedController.add(measurement);
        }
      },
      onError: (dynamic error) {
        print('Speed EventChannel error: $error');
      },
    );
  }

  @override
  Future<SpeedMeasurement> measureSpeed() async {
    final stopwatch = Stopwatch()..start();

    try {
      // Check network availability first
      if (!await isNetworkAvailable()) {
        return SpeedMeasurement.failure(error: 'No internet connection');
      }

      final httpClient = HttpClient();
      httpClient.connectionTimeout = const Duration(seconds: 5);

      final request = await httpClient.getUrl(Uri.parse(kSpeedTestUrl));
      final response = await request.close();

      if (response.statusCode != 200) {
        return SpeedMeasurement.failure(
          error: 'HTTP error: ${response.statusCode}',
        );
      }

      int bytesDownloaded = 0;
      final maxTestDuration = const Duration(seconds: 5);
      final testEndTime = DateTime.now().add(maxTestDuration);

      await for (final chunk in response) {
        bytesDownloaded += chunk.length;

        if (DateTime.now().isAfter(testEndTime)) {
          break;
        }
      }

      stopwatch.stop();
      final durationSeconds = stopwatch.elapsedMilliseconds / 1000.0;

      if (durationSeconds <= 0) {
        return SpeedMeasurement.failure(error: 'Test duration too short');
      }

      final megabytesDownloaded = bytesDownloaded / (1024 * 1024);
      final speedMbps = (megabytesDownloaded * 8) / durationSeconds;

      final measurement = SpeedMeasurement.success(
        speedMbps: speedMbps,
        testDuration: stopwatch.elapsed,
        bytesDownloaded: bytesDownloaded,
      );

      _lastMeasurement = measurement;
      return measurement;
    } catch (e) {
      stopwatch.stop();
      return SpeedMeasurement.failure(error: e.toString());
    }
  }

  @override
  Future<void> startPeriodicChecking(Duration interval) async {
    await stopPeriodicChecking();

    _isPeriodicCheckingActive = true;

    // Perform initial check immediately
    final initialMeasurement = await measureSpeed();
    _speedController.add(initialMeasurement);

    // Set up periodic timer
    _periodicTimer = Timer.periodic(interval, (timer) async {
      if (!_isPeriodicCheckingActive) {
        timer.cancel();
        return;
      }

      final measurement = await measureSpeed();
      _speedController.add(measurement);
    });
  }

  @override
  Future<void> stopPeriodicChecking() async {
    _isPeriodicCheckingActive = false;
    _periodicTimer?.cancel();
    _periodicTimer = null;
  }

  @override
  bool get isPeriodicCheckingActive => _isPeriodicCheckingActive;

  @override
  Stream<SpeedMeasurement> get speedStream => _speedController.stream;

  @override
  SpeedMeasurement? get lastMeasurement => _lastMeasurement;

  @override
  Future<bool> isNetworkAvailable() async {
    try {
      final result = await InternetAddress.lookup('cloudflare.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    }
  }

  @override
  void dispose() {
    stopPeriodicChecking();
    _eventSubscription?.cancel();
    _speedController.close();
  }
}
