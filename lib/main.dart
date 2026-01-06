/// Main entry point for the O2 Auto Renewal application.
///
/// Initializes Hive storage, registers adapters, and starts the app.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/repositories/hive_renewal_repository.dart';
import 'data/repositories/hive_settings_repository.dart';
import 'domain/entities/renewal_event.dart';
import 'domain/entities/app_settings.dart';
import 'presentation/app.dart';
import 'presentation/providers/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(RenewalTriggerAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(EventOutcomeAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(RenewalEventAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(AppSettingsAdapter());
  }

  // Initialize repositories BEFORE creating ProviderScope
  final renewalRepository = HiveRenewalRepository();
  await renewalRepository.init();

  final settingsRepository = HiveSettingsRepository();
  await settingsRepository.init();

  runApp(
    ProviderScope(
      overrides: [
        // Provide the initialized repositories
        renewalRepositoryProvider.overrideWithValue(renewalRepository),
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
      ],
      child: const App(),
    ),
  );
}
