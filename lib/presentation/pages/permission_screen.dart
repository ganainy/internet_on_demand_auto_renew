/// Permission screen that shows on first launch.
///
/// Explains why permissions are needed and blocks app access until granted.
library;

import 'package:flutter/material.dart';

import '../providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen showing permission rationale and request.
class PermissionScreen extends ConsumerStatefulWidget {
  final VoidCallback onPermissionsGranted;

  const PermissionScreen({super.key, required this.onPermissionsGranted});

  @override
  ConsumerState<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends ConsumerState<PermissionScreen> {
  bool _isRequesting = false;
  bool _permissionDenied = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // App icon
              Icon(
                Icons.sms_outlined,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),

              // Title
              Text(
                'SMS Permissions Required',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Description
              Text(
                'This app needs SMS permissions to:',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Permission explanations
              _buildPermissionItem(
                context,
                Icons.send,
                'Send SMS',
                'Send renewal requests to O2 (80112)',
              ),
              const SizedBox(height: 12),
              _buildPermissionItem(
                context,
                Icons.inbox,
                'Receive SMS',
                'Detect O2 data exhaustion notifications',
              ),
              const SizedBox(height: 12),
              _buildPermissionItem(
                context,
                Icons.visibility,
                'Read SMS',
                'Process incoming messages for triggers',
              ),

              const SizedBox(height: 32),

              if (_permissionDenied) ...[
                // Show instructions when permission denied
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        color: theme.colorScheme.onErrorContainer,
                        size: 32,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Permissions Denied',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please grant SMS permissions manually:\n\n'
                        '1. Open Settings → Apps\n'
                        '2. Find "O2 Auto Renewal"\n'
                        '3. Tap Permissions\n'
                        '4. Enable SMS permissions\n'
                        '5. Return to this app',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onErrorContainer,
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              const Spacer(),

              // Grant permission button
              ElevatedButton.icon(
                onPressed: _isRequesting ? null : _requestPermissions,
                icon: _isRequesting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(
                  _permissionDenied ? 'Check Again' : 'Grant Permissions',
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
              ),

              const SizedBox(height: 16),

              // Legal notice
              Text(
                'By using this app, you agree to the terms in the README.\n'
                'This app is for educational purposes only.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _requestPermissions() async {
    setState(() {
      _isRequesting = true;
      _permissionDenied = false;
    });

    try {
      final smsService = ref.read(smsServiceProvider);
      final granted = await smsService.requestPermission();

      if (granted) {
        widget.onPermissionsGranted();
      } else {
        setState(() {
          _permissionDenied = true;
        });
      }
    } finally {
      setState(() {
        _isRequesting = false;
      });
    }
  }
}
