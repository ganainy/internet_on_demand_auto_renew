import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:internet_on_demand_auto_renew/domain/entities/speed_measurement.dart';
import 'package:internet_on_demand_auto_renew/presentation/widgets/speed_indicator.dart';

void main() {
  group('SpeedIndicator Widget', () {
    testWidgets('shows "No data" when measurement is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SpeedIndicator(measurement: null, thresholdMbps: 5.0),
          ),
        ),
      );

      expect(find.text('No data'), findsOneWidget);
    });

    testWidgets('shows formatted speed when measurement exists', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SpeedIndicator(
              measurement: SpeedMeasurement.success(speedMbps: 25.5),
              thresholdMbps: 5.0,
            ),
          ),
        ),
      );

      expect(find.text('25.50 Mbps'), findsOneWidget);
    });

    testWidgets('shows Speed OK when above threshold', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SpeedIndicator(
              measurement: SpeedMeasurement.success(speedMbps: 10.0),
              thresholdMbps: 5.0,
            ),
          ),
        ),
      );

      expect(find.text('Speed OK'), findsOneWidget);
    });

    testWidgets('shows warning when below threshold', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SpeedIndicator(
              measurement: SpeedMeasurement.success(speedMbps: 2.0),
              thresholdMbps: 5.0,
            ),
          ),
        ),
      );

      expect(find.text('Speed below threshold'), findsOneWidget);
    });

    testWidgets('shows loading indicator when checking', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SpeedIndicator(
              measurement: null,
              thresholdMbps: 5.0,
              isChecking: true,
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays threshold value', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SpeedIndicator(measurement: null, thresholdMbps: 5.0),
          ),
        ),
      );

      expect(find.text('Threshold: 5.0 Mbps'), findsOneWidget);
    });
  });
}
