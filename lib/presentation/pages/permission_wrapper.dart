/// Permission wrapper that checks permissions on app start.
///
/// Shows permission screen if SMS permissions are not granted,
/// otherwise shows the main app content.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import 'home_page.dart';
import 'permission_screen.dart';

/// Wrapper that gates app access behind permission check.
class PermissionWrapper extends ConsumerStatefulWidget {
  const PermissionWrapper({super.key});

  @override
  ConsumerState<PermissionWrapper> createState() => _PermissionWrapperState();
}

class _PermissionWrapperState extends ConsumerState<PermissionWrapper> {
  bool? _hasPermission;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    final smsService = ref.read(smsServiceProvider);
    final hasPermission = await smsService.hasPermission();
    setState(() {
      _hasPermission = hasPermission;
    });
  }

  void _onPermissionsGranted() {
    setState(() {
      _hasPermission = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show loading while checking
    if (_hasPermission == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Show permission screen if not granted
    if (_hasPermission == false) {
      return PermissionScreen(onPermissionsGranted: _onPermissionsGranted);
    }

    // Show main app
    return const HomePage();
  }
}
