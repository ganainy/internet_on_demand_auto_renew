/// Settings page for configuring app behavior.
///
/// Allows users to customize thresholds, intervals, and messaging options.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../providers/providers.dart';
import '../providers/renewal_notifier.dart';

/// Settings configuration page.
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  late TextEditingController _thresholdController;
  late TextEditingController _intervalController;
  late TextEditingController _cooldownController;
  late TextEditingController _phoneController;
  late TextEditingController _messageController;

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _thresholdController = TextEditingController();
    _intervalController = TextEditingController();
    _cooldownController = TextEditingController();
    _phoneController = TextEditingController();
    _messageController = TextEditingController();
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _intervalController.dispose();
    _cooldownController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _initControllers(AppSettings settings) {
    if (_thresholdController.text.isEmpty) {
      _thresholdController.text = settings.speedThresholdMbps.toString();
      _intervalController.text = settings.checkIntervalSeconds.toString();
      _cooldownController.text = settings.cooldownSeconds.toString();
      _phoneController.text = settings.targetPhoneNumber;
      _messageController.text = settings.renewalMessage;
    }
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  Future<void> _saveSettings() async {
    final notifier = ref.read(renewalNotifierProvider.notifier);
    final currentSettings = ref.read(renewalNotifierProvider).settings;

    try {
      final newSettings = currentSettings.copyWith(
        speedThresholdMbps:
            double.tryParse(_thresholdController.text) ??
            currentSettings.speedThresholdMbps,
        checkIntervalSeconds:
            int.tryParse(_intervalController.text) ??
            currentSettings.checkIntervalSeconds,
        cooldownSeconds:
            int.tryParse(_cooldownController.text) ??
            currentSettings.cooldownSeconds,
        targetPhoneNumber: _phoneController.text.isNotEmpty
            ? _phoneController.text
            : currentSettings.targetPhoneNumber,
        renewalMessage: _messageController.text.isNotEmpty
            ? _messageController.text
            : currentSettings.renewalMessage,
      );

      await notifier.updateSettings(newSettings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings saved'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() => _hasChanges = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _resetToDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Defaults'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final defaults = AppSettings.defaults();
      _thresholdController.text = defaults.speedThresholdMbps.toString();
      _intervalController.text = defaults.checkIntervalSeconds.toString();
      _cooldownController.text = defaults.cooldownSeconds.toString();
      _phoneController.text = defaults.targetPhoneNumber;
      _messageController.text = defaults.renewalMessage;

      await ref.read(updateSettingsUseCaseProvider).resetToDefaults();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Settings reset to defaults'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() => _hasChanges = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final renewalState = ref.watch(renewalNotifierProvider);

    _initControllers(renewalState.settings);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          if (_hasChanges)
            TextButton(onPressed: _saveSettings, child: const Text('Save')),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'reset') {
                _resetToDefaults();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reset',
                child: ListTile(
                  leading: Icon(Icons.restore),
                  title: Text('Reset to Defaults'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Speed Settings
          _buildSectionHeader(context, 'Speed Monitoring', Icons.speed),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _thresholdController,
            label: 'Speed Threshold (Mbps)',
            hint: 'Trigger renewal when speed falls below this value',
            icon: Icons.trending_down,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
            ],
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _intervalController,
            label: 'Check Interval (seconds)',
            hint: 'How often to check internet speed',
            icon: Icons.timer,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 24),

          // Cooldown Settings
          _buildSectionHeader(context, 'Rate Limiting', Icons.hourglass_empty),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _cooldownController,
            label: 'Cooldown Period (seconds)',
            hint: 'Minimum time between SMS sends',
            icon: Icons.lock_clock,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 24),

          // SMS Settings
          _buildSectionHeader(context, 'SMS Configuration', Icons.sms),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _phoneController,
            label: 'Target Phone Number',
            hint: 'O2 service number',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _messageController,
            label: 'Renewal Message',
            hint: 'Message to send for renewal',
            icon: Icons.message,
          ),
          const SizedBox(height: 32),

          // Info Card
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Settings are applied immediately when saved. Speed monitoring will restart with new interval.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: (_) => _markChanged(),
    );
  }
}
