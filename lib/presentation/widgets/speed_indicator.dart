/// Speed indicator widget showing current download speed.
///
/// Displays the speed with color-coded indication based on threshold.
library;

import 'package:flutter/material.dart';

import '../../domain/entities/speed_measurement.dart';

/// Widget displaying current internet speed with visual indication.
class SpeedIndicator extends StatelessWidget {
  final SpeedMeasurement? measurement;
  final double thresholdMbps;
  final bool isChecking;

  const SpeedIndicator({
    super.key,
    this.measurement,
    required this.thresholdMbps,
    this.isChecking = false,
  });

  Color _getSpeedColor() {
    if (measurement == null || isChecking) return Colors.grey;
    if (!measurement!.isSuccessful) return Colors.red;

    if (measurement!.speedMbps >= thresholdMbps) {
      return Colors.green;
    } else {
      return Colors.red;
    }
  }

  IconData _getSpeedIcon() {
    if (measurement == null || isChecking) return Icons.speed;
    if (!measurement!.isSuccessful) return Icons.error_outline;

    if (measurement!.speedMbps >= thresholdMbps) {
      return Icons.speed;
    } else {
      return Icons.speed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getSpeedColor();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_getSpeedIcon(), size: 48, color: color),
            const SizedBox(height: 16),
            if (isChecking)
              const CircularProgressIndicator()
            else
              Text(
                measurement?.formattedSpeed ?? 'No data',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Threshold: ${thresholdMbps.toStringAsFixed(1)} Mbps',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (measurement != null && !isChecking) ...[
              const SizedBox(height: 4),
              Text(
                measurement!.speedMbps >= thresholdMbps
                    ? 'Speed OK'
                    : 'Speed below threshold',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
