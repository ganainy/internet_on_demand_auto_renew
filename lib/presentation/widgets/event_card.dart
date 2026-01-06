/// Event card widget displaying a single renewal event.
///
/// Shows event type, message, timestamp, and relevant metrics.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/renewal_event.dart';

/// Card widget displaying a renewal event.
class EventCard extends StatelessWidget {
  final RenewalEvent event;

  const EventCard({super.key, required this.event});

  Color _getBackgroundColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (event.outcome) {
      case EventOutcome.success:
        return isDark
            ? Colors.green.shade900.withOpacity(0.3)
            : Colors.green.shade50;
      case EventOutcome.rateLimited:
        return isDark
            ? Colors.orange.shade900.withOpacity(0.3)
            : Colors.orange.shade50;
      case EventOutcome.permissionDenied:
        return isDark
            ? Colors.red.shade900.withOpacity(0.3)
            : Colors.red.shade50;
      case EventOutcome.error:
        return isDark
            ? Colors.red.shade900.withOpacity(0.3)
            : Colors.red.shade50;
      case EventOutcome.info:
        return isDark
            ? Colors.blue.shade900.withOpacity(0.3)
            : Colors.blue.shade50;
    }
  }

  Color _getIconColor() {
    switch (event.outcome) {
      case EventOutcome.success:
        return Colors.green;
      case EventOutcome.rateLimited:
        return Colors.orange;
      case EventOutcome.permissionDenied:
        return Colors.red;
      case EventOutcome.error:
        return Colors.red;
      case EventOutcome.info:
        return Colors.blue;
    }
  }

  IconData _getIcon() {
    switch (event.outcome) {
      case EventOutcome.success:
        return Icons.check_circle;
      case EventOutcome.rateLimited:
        return Icons.timer;
      case EventOutcome.permissionDenied:
        return Icons.lock;
      case EventOutcome.error:
        return Icons.error;
      case EventOutcome.info:
        return Icons.info;
    }
  }

  String _getTriggerLabel() {
    switch (event.trigger) {
      case RenewalTrigger.speedBased:
        return 'Speed-based';
      case RenewalTrigger.smsBased:
        return 'SMS-based';
      case RenewalTrigger.manual:
        return 'Manual';
    }
  }

  IconData _getTriggerIcon() {
    switch (event.trigger) {
      case RenewalTrigger.speedBased:
        return Icons.speed;
      case RenewalTrigger.smsBased:
        return Icons.sms;
      case RenewalTrigger.manual:
        return Icons.touch_app;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd MMM, HH:mm');

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: _getBackgroundColor(context),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with icon and chips
            Row(
              children: [
                Icon(_getIcon(), color: _getIconColor(), size: 24),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    _getTriggerLabel(),
                    style: theme.textTheme.labelSmall,
                  ),
                  avatar: Icon(_getTriggerIcon(), size: 16),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                ),
                const Spacer(),
                Text(
                  dateFormat.format(event.timestamp),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Message
            Text(
              event.message ?? 'No message',
              style: theme.textTheme.bodyMedium,
            ),

            // Speed info if available
            if (event.speedMbps != null || event.thresholdMbps != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (event.speedMbps != null) ...[
                    Icon(
                      Icons.download,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${event.speedMbps!.toStringAsFixed(2)} Mbps',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  if (event.speedMbps != null && event.thresholdMbps != null)
                    const SizedBox(width: 16),
                  if (event.thresholdMbps != null) ...[
                    Icon(
                      Icons.trending_down,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Threshold: ${event.thresholdMbps!.toStringAsFixed(1)} Mbps',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
