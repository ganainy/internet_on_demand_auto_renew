/// Home page displaying the main dashboard.
///
/// Shows current speed, renewal controls, and recent events.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../providers/renewal_notifier.dart';
import '../widgets/cooldown_button.dart';
import '../widgets/event_card.dart';
import '../widgets/renewal_toggle.dart';
import '../widgets/speed_indicator.dart';
import 'settings_page.dart';

/// Main home page of the application.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final renewalState = ref.watch(renewalNotifierProvider);
    final renewalNotifier = ref.read(renewalNotifierProvider.notifier);
    final eventsAsync = ref.watch(renewalEventsProvider);
    final renewalCountAsync = ref.watch(renewalCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('O2 Auto Renewal'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsPage()));
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => renewalNotifier.checkSpeedNow(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Master Switch
              _buildMasterSwitch(context, renewalState, renewalNotifier),
              const SizedBox(height: 16),

              // Speed Indicator
              SpeedIndicator(
                measurement: renewalState.currentSpeed,
                thresholdMbps: renewalState.settings.speedThresholdMbps,
                isChecking: renewalState.isLoading,
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: renewalState.isLoading
                          ? null
                          : () => renewalNotifier.checkSpeedNow(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Check Speed'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CooldownButton(
                      label: 'Send Renewal',
                      icon: Icons.send,
                      isLoading: renewalState.isLoading,
                      onPressed: () => renewalNotifier.manualRenew(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Renewal Count
              renewalCountAsync.when(
                data: (count) => _buildRenewalCounter(context, count),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),

              // Toggle Controls
              RenewalToggle(
                title: 'Speed-based Renewal',
                description:
                    'Automatically renew when speed drops below threshold',
                icon: Icons.speed,
                isEnabled: renewalState.settings.isSpeedBasedEnabled,
                onChanged: renewalState.settings.isAppEnabled
                    ? (value) => renewalNotifier.toggleSpeedBasedEnabled(value)
                    : null,
                activeColor: Colors.blue,
              ),
              const SizedBox(height: 12),
              RenewalToggle(
                title: 'SMS-based Renewal',
                description: 'Automatically reply to O2 renewal messages',
                icon: Icons.sms,
                isEnabled: renewalState.settings.isSmsBasedEnabled,
                onChanged: renewalState.settings.isAppEnabled
                    ? (value) => renewalNotifier.toggleSmsBasedEnabled(value)
                    : null,
                activeColor: Colors.green,
              ),
              const SizedBox(height: 24),

              // Recent Events
              Text(
                'Recent Events',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              eventsAsync.when(
                data: (events) {
                  if (events.isEmpty) {
                    return _buildEmptyEvents(context);
                  }
                  return Column(
                    children: events
                        .take(10)
                        .map(
                          (event) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: EventCard(event: event),
                          ),
                        )
                        .toList(),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Text('Error: $error'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMasterSwitch(
    BuildContext context,
    RenewalState state,
    RenewalNotifier notifier,
  ) {
    final theme = Theme.of(context);
    final isEnabled = state.settings.isAppEnabled;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isEnabled
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(
              isEnabled ? Icons.power_settings_new : Icons.power_off,
              size: 32,
              color: isEnabled
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEnabled ? 'Auto Renewal Active' : 'Auto Renewal Disabled',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isEnabled
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    isEnabled
                        ? 'Monitoring speed and SMS'
                        : 'Tap to enable auto renewal',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isEnabled
                          ? theme.colorScheme.onPrimaryContainer.withOpacity(
                              0.7,
                            )
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: isEnabled,
              onChanged: (value) => notifier.toggleAppEnabled(value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRenewalCounter(BuildContext context, int count) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.repeat, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            'Renewed $count times',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyEvents(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.history,
            size: 48,
            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No events yet',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            'Events will appear here when renewal actions occur',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
