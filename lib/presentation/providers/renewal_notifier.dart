/// State notifier for managing app-wide renewal state.
///
/// Coordinates between UI actions and business logic, handling
/// speed monitoring, SMS responses, and manual renewals.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/entities/incoming_sms.dart';
import '../../domain/entities/renewal_event.dart';
import '../../domain/entities/speed_measurement.dart';
import '../../domain/use_cases/check_and_renew_use_case.dart';
import '../../domain/use_cases/manual_renew_use_case.dart';
import '../../domain/use_cases/update_settings_use_case.dart';
import '../../domain/services/speed_service.dart';
import '../../domain/services/sms_service.dart';
import '../../domain/repositories/settings_repository.dart';
import 'providers.dart';

/// State for the renewal notifier.
class RenewalState {
  final bool isLoading;
  final SpeedMeasurement? currentSpeed;
  final AppSettings settings;
  final String? errorMessage;
  final RenewalEvent? lastEvent;

  const RenewalState({
    this.isLoading = false,
    this.currentSpeed,
    this.settings = const AppSettings(),
    this.errorMessage,
    this.lastEvent,
  });

  RenewalState copyWith({
    bool? isLoading,
    SpeedMeasurement? currentSpeed,
    AppSettings? settings,
    String? errorMessage,
    RenewalEvent? lastEvent,
  }) {
    return RenewalState(
      isLoading: isLoading ?? this.isLoading,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      settings: settings ?? this.settings,
      errorMessage: errorMessage,
      lastEvent: lastEvent ?? this.lastEvent,
    );
  }
}

/// Notifier for managing renewal state and actions.
class RenewalNotifier extends StateNotifier<RenewalState> {
  final CheckAndRenewUseCase _checkAndRenewUseCase;
  final ManualRenewUseCase _manualRenewUseCase;
  final UpdateSettingsUseCase _updateSettingsUseCase;
  final SpeedService _speedService;
  final SmsService _smsService;
  final SettingsRepository _settingsRepository;

  StreamSubscription<SpeedMeasurement>? _speedSubscription;
  StreamSubscription<IncomingSms>? _smsSubscription;
  StreamSubscription<AppSettings>? _settingsSubscription;

  RenewalNotifier({
    required CheckAndRenewUseCase checkAndRenewUseCase,
    required ManualRenewUseCase manualRenewUseCase,
    required UpdateSettingsUseCase updateSettingsUseCase,
    required SpeedService speedService,
    required SmsService smsService,
    required SettingsRepository settingsRepository,
  }) : _checkAndRenewUseCase = checkAndRenewUseCase,
       _manualRenewUseCase = manualRenewUseCase,
       _updateSettingsUseCase = updateSettingsUseCase,
       _speedService = speedService,
       _smsService = smsService,
       _settingsRepository = settingsRepository,
       super(const RenewalState()) {
    _init();
  }

  Future<void> _init() async {
    // Load initial settings
    final settings = await _settingsRepository.getSettings();
    state = state.copyWith(settings: settings);

    // Subscribe to settings changes
    _settingsSubscription = _settingsRepository.watchSettings().listen((
      settings,
    ) {
      state = state.copyWith(settings: settings);
      _updateSpeedMonitoring(settings);
    });

    // Subscribe to speed measurements
    _speedSubscription = _speedService.speedStream.listen(_onSpeedMeasurement);

    // Subscribe to incoming SMS
    _smsSubscription = _smsService.incomingSmsStream.listen(_onIncomingSms);

    // Start speed monitoring if enabled
    if (settings.isAppEnabled && settings.isSpeedBasedEnabled) {
      await _speedService.startPeriodicChecking(settings.checkInterval);
    }
  }

  void _onSpeedMeasurement(SpeedMeasurement measurement) async {
    state = state.copyWith(currentSpeed: measurement);

    // Check if we should trigger renewal
    if (state.settings.isAppEnabled &&
        state.settings.isSpeedBasedEnabled &&
        measurement.isSuccessful &&
        measurement.isBelowThreshold(state.settings.speedThresholdMbps)) {
      final event = await _checkAndRenewUseCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: measurement.speedMbps,
      );
      state = state.copyWith(lastEvent: event);
    }
  }

  void _onIncomingSms(IncomingSms sms) async {
    // Check if this SMS should trigger renewal
    if (state.settings.isAppEnabled &&
        state.settings.isSmsBasedEnabled &&
        sms.shouldTriggerRenewal) {
      final event = await _checkAndRenewUseCase.execute(
        trigger: RenewalTrigger.smsBased,
      );
      state = state.copyWith(lastEvent: event);
    }
  }

  void _updateSpeedMonitoring(AppSettings settings) async {
    if (settings.isAppEnabled && settings.isSpeedBasedEnabled) {
      await _speedService.startPeriodicChecking(settings.checkInterval);
    } else {
      await _speedService.stopPeriodicChecking();
    }
  }

  /// Triggers a manual speed check.
  Future<void> checkSpeedNow() async {
    state = state.copyWith(isLoading: true);
    try {
      final measurement = await _speedService.measureSpeed();
      state = state.copyWith(currentSpeed: measurement, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to measure speed: $e',
      );
    }
  }

  /// Triggers a manual renewal.
  Future<void> manualRenew() async {
    state = state.copyWith(isLoading: true);
    try {
      final event = await _manualRenewUseCase.execute();
      state = state.copyWith(isLoading: false, lastEvent: event);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to send renewal: $e',
      );
    }
  }

  /// Updates the app settings.
  Future<void> updateSettings(AppSettings settings) async {
    try {
      await _updateSettingsUseCase.execute(settings);
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }

  /// Toggles the master app switch.
  Future<void> toggleAppEnabled(bool enabled) async {
    final newSettings = state.settings.copyWith(isAppEnabled: enabled);
    await updateSettings(newSettings);
  }

  /// Toggles speed-based renewal.
  Future<void> toggleSpeedBasedEnabled(bool enabled) async {
    final newSettings = state.settings.copyWith(isSpeedBasedEnabled: enabled);
    await updateSettings(newSettings);
  }

  /// Toggles SMS-based renewal.
  Future<void> toggleSmsBasedEnabled(bool enabled) async {
    final newSettings = state.settings.copyWith(isSmsBasedEnabled: enabled);
    await updateSettings(newSettings);
  }

  /// Clears any error message.
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  @override
  void dispose() {
    _speedSubscription?.cancel();
    _smsSubscription?.cancel();
    _settingsSubscription?.cancel();
    super.dispose();
  }
}

/// Provider for the renewal notifier.
final renewalNotifierProvider =
    StateNotifierProvider<RenewalNotifier, RenewalState>((ref) {
      return RenewalNotifier(
        checkAndRenewUseCase: ref.watch(checkAndRenewUseCaseProvider),
        manualRenewUseCase: ref.watch(manualRenewUseCaseProvider),
        updateSettingsUseCase: ref.watch(updateSettingsUseCaseProvider),
        speedService: ref.watch(speedServiceProvider),
        smsService: ref.watch(smsServiceProvider),
        settingsRepository: ref.watch(settingsRepositoryProvider),
      );
    });
