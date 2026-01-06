/// Riverpod providers for the application.
///
/// Provides dependency injection and state management for the app.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/cooldown_manager.dart';
import '../../data/repositories/hive_renewal_repository.dart';
import '../../data/repositories/hive_settings_repository.dart';
import '../../data/services/android_sms_service.dart';
import '../../data/services/android_speed_service.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/renewal_event.dart';
import '../../domain/entities/speed_measurement.dart';
import '../../domain/repositories/renewal_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/services/sms_service.dart';
import '../../domain/services/speed_service.dart';
import '../../domain/use_cases/check_and_renew_use_case.dart';
import '../../domain/use_cases/manual_renew_use_case.dart';
import '../../domain/use_cases/update_settings_use_case.dart';

// ============================================================================
// Repository Providers (initialized externally)
// ============================================================================

/// Provider for the initialized renewal repository.
/// Must be overridden with an initialized instance in ProviderScope.
final renewalRepositoryProvider = Provider<RenewalRepository>((ref) {
  throw UnimplementedError('renewalRepositoryProvider must be overridden');
});

/// Provider for the initialized settings repository.
/// Must be overridden with an initialized instance in ProviderScope.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  throw UnimplementedError('settingsRepositoryProvider must be overridden');
});

// ============================================================================
// Service Providers
// ============================================================================

/// Provider for the SMS service.
final smsServiceProvider = Provider<SmsService>((ref) {
  final service = AndroidSmsService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

/// Provider for the speed service.
final speedServiceProvider = Provider<SpeedService>((ref) {
  final service = AndroidSpeedService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

// ============================================================================
// Use Case Providers
// ============================================================================

/// Provider for the check and renew use case.
final checkAndRenewUseCaseProvider = Provider<CheckAndRenewUseCase>((ref) {
  return CheckAndRenewUseCase(
    renewalRepository: ref.watch(renewalRepositoryProvider),
    settingsRepository: ref.watch(settingsRepositoryProvider),
    smsService: ref.watch(smsServiceProvider),
  );
});

/// Provider for the manual renew use case.
final manualRenewUseCaseProvider = Provider<ManualRenewUseCase>((ref) {
  return ManualRenewUseCase(
    renewalRepository: ref.watch(renewalRepositoryProvider),
    settingsRepository: ref.watch(settingsRepositoryProvider),
    smsService: ref.watch(smsServiceProvider),
  );
});

/// Provider for the update settings use case.
final updateSettingsUseCaseProvider = Provider<UpdateSettingsUseCase>((ref) {
  return UpdateSettingsUseCase(
    settingsRepository: ref.watch(settingsRepositoryProvider),
  );
});

// ============================================================================
// State Providers
// ============================================================================

/// Provider for the current settings.
final settingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

/// Provider for renewal events.
final renewalEventsProvider = StreamProvider<List<RenewalEvent>>((ref) {
  return ref.watch(renewalRepositoryProvider).watchEvents();
});

/// Provider for the current speed measurement.
final currentSpeedProvider = StreamProvider<SpeedMeasurement>((ref) {
  return ref.watch(speedServiceProvider).speedStream;
});

/// Provider for incoming SMS messages.
final incomingSmsProvider = StreamProvider((ref) {
  return ref.watch(smsServiceProvider).incomingSmsStream;
});

/// Provider for the renewal success count.
final renewalCountProvider = FutureProvider<int>((ref) async {
  return ref.watch(renewalRepositoryProvider).getSuccessCount();
});

/// Provider for the cooldown remaining time.
final cooldownRemainingProvider = Provider<Duration>((ref) {
  return CooldownManager.instance.remainingCooldown;
});

/// Provider for checking if cooldown is active.
final canSendProvider = Provider<bool>((ref) {
  return CooldownManager.instance.canSend;
});
