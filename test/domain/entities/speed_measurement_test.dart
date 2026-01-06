import 'package:flutter_test/flutter_test.dart';

import 'package:internet_on_demand_auto_renew/domain/entities/speed_measurement.dart';

void main() {
  group('SpeedMeasurement', () {
    test('success factory creates successful measurement', () {
      final measurement = SpeedMeasurement.success(
        speedMbps: 25.5,
        testDuration: const Duration(seconds: 3),
        bytesDownloaded: 5000000,
      );

      expect(measurement.isSuccessful, isTrue);
      expect(measurement.speedMbps, 25.5);
      expect(measurement.error, isNull);
      expect(measurement.testDuration, const Duration(seconds: 3));
    });

    test('failure factory creates failed measurement', () {
      final measurement = SpeedMeasurement.failure(error: 'Network error');

      expect(measurement.isSuccessful, isFalse);
      expect(measurement.speedMbps, 0.0);
      expect(measurement.error, 'Network error');
    });

    test('isBelowThreshold returns true when speed is below threshold', () {
      final measurement = SpeedMeasurement.success(speedMbps: 3.5);

      expect(measurement.isBelowThreshold(5.0), isTrue);
    });

    test('isBelowThreshold returns false when speed is above threshold', () {
      final measurement = SpeedMeasurement.success(speedMbps: 10.0);

      expect(measurement.isBelowThreshold(5.0), isFalse);
    });

    test('isBelowThreshold returns false for failed measurements', () {
      final measurement = SpeedMeasurement.failure(error: 'Error');

      expect(measurement.isBelowThreshold(5.0), isFalse);
    });

    test('formattedSpeed returns formatted string for success', () {
      final measurement = SpeedMeasurement.success(speedMbps: 25.567);

      expect(measurement.formattedSpeed, '25.57 Mbps');
    });

    test('formattedSpeed returns Error for failure', () {
      final measurement = SpeedMeasurement.failure(error: 'Error');

      expect(measurement.formattedSpeed, 'Error');
    });

    test('equality works correctly', () {
      final time = DateTime(2024, 1, 15, 12, 0, 0);

      final measurement1 = SpeedMeasurement(speedMbps: 25.5, timestamp: time);

      final measurement2 = SpeedMeasurement(speedMbps: 25.5, timestamp: time);

      expect(measurement1, equals(measurement2));
    });
  });
}
