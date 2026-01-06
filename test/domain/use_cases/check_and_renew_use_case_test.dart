import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:internet_on_demand_auto_renew/core/utils/cooldown_manager.dart';
import 'package:internet_on_demand_auto_renew/domain/entities/renewal_event.dart';
import 'package:internet_on_demand_auto_renew/domain/entities/app_settings.dart';
import 'package:internet_on_demand_auto_renew/domain/repositories/renewal_repository.dart';
import 'package:internet_on_demand_auto_renew/domain/repositories/settings_repository.dart';
import 'package:internet_on_demand_auto_renew/domain/services/sms_service.dart';
import 'package:internet_on_demand_auto_renew/domain/use_cases/check_and_renew_use_case.dart';

// Mock classes
class MockRenewalRepository extends Mock implements RenewalRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockSmsService extends Mock implements SmsService {}

class MockCooldownManager extends Mock implements CooldownManager {}

class MockUuid extends Mock {
  String v4() => 'test-uuid-1234';
}

void main() {
  late CheckAndRenewUseCase useCase;
  late MockRenewalRepository mockRenewalRepository;
  late MockSettingsRepository mockSettingsRepository;
  late MockSmsService mockSmsService;
  late MockCooldownManager mockCooldownManager;

  setUp(() {
    mockRenewalRepository = MockRenewalRepository();
    mockSettingsRepository = MockSettingsRepository();
    mockSmsService = MockSmsService();
    mockCooldownManager = MockCooldownManager();

    // Register fallback values
    registerFallbackValue(
      RenewalEvent(
        id: 'test',
        timestamp: DateTime.now(),
        trigger: RenewalTrigger.manual,
        outcome: EventOutcome.success,
      ),
    );

    useCase = CheckAndRenewUseCase(
      renewalRepository: mockRenewalRepository,
      settingsRepository: mockSettingsRepository,
      smsService: mockSmsService,
      cooldownManager: mockCooldownManager,
    );
  });

  group('CheckAndRenewUseCase', () {
    test('returns info event when app is disabled', () async {
      // Arrange
      when(
        () => mockSettingsRepository.getSettings(),
      ).thenAnswer((_) async => const AppSettings(isAppEnabled: false));
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(trigger: RenewalTrigger.speedBased);

      // Assert
      expect(result.outcome, EventOutcome.info);
      expect(result.message, contains('disabled'));
      verify(() => mockRenewalRepository.saveEvent(any())).called(1);
    });

    test('returns info event when speed-based is disabled', () async {
      // Arrange
      when(() => mockSettingsRepository.getSettings()).thenAnswer(
        (_) async =>
            const AppSettings(isAppEnabled: true, isSpeedBasedEnabled: false),
      );
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: 2.0,
      );

      // Assert
      expect(result.outcome, EventOutcome.info);
      expect(result.message, contains('Speed-based'));
    });

    test('returns info event when speed is above threshold', () async {
      // Arrange
      when(() => mockSettingsRepository.getSettings()).thenAnswer(
        (_) async => const AppSettings(
          isAppEnabled: true,
          isSpeedBasedEnabled: true,
          speedThresholdMbps: 5.0,
        ),
      );
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: 10.0, // Above threshold
      );

      // Assert
      expect(result.outcome, EventOutcome.info);
      expect(result.message, contains('above threshold'));
      expect(result.speedMbps, 10.0);
    });

    test('returns rate limited event when cooldown is active', () async {
      // Arrange
      when(() => mockSettingsRepository.getSettings()).thenAnswer(
        (_) async => const AppSettings(
          isAppEnabled: true,
          isSpeedBasedEnabled: true,
          speedThresholdMbps: 5.0,
        ),
      );
      when(() => mockCooldownManager.canSend).thenReturn(false);
      when(
        () => mockCooldownManager.remainingCooldown,
      ).thenReturn(const Duration(seconds: 30));
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: 2.0, // Below threshold
      );

      // Assert
      expect(result.outcome, EventOutcome.rateLimited);
      expect(result.message, contains('30'));
    });

    test('returns permission denied when SMS permission missing', () async {
      // Arrange
      when(() => mockSettingsRepository.getSettings()).thenAnswer(
        (_) async => const AppSettings(
          isAppEnabled: true,
          isSpeedBasedEnabled: true,
          speedThresholdMbps: 5.0,
        ),
      );
      when(() => mockCooldownManager.canSend).thenReturn(true);
      when(() => mockSmsService.hasPermission()).thenAnswer((_) async => false);
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: 2.0,
      );

      // Assert
      expect(result.outcome, EventOutcome.permissionDenied);
    });

    test('sends SMS and returns success when all conditions met', () async {
      // Arrange
      const settings = AppSettings(
        isAppEnabled: true,
        isSpeedBasedEnabled: true,
        speedThresholdMbps: 5.0,
        targetPhoneNumber: '80112',
        renewalMessage: 'weiter',
      );

      when(
        () => mockSettingsRepository.getSettings(),
      ).thenAnswer((_) async => settings);
      when(() => mockCooldownManager.canSend).thenReturn(true);
      when(() => mockSmsService.hasPermission()).thenAnswer((_) async => true);
      when(
        () => mockSmsService.sendSms(any(), any()),
      ).thenAnswer((_) async => SmsSendResult.success);
      when(() => mockCooldownManager.markSent()).thenReturn(null);
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: 2.0,
      );

      // Assert
      expect(result.outcome, EventOutcome.success);
      verify(() => mockSmsService.sendSms('80112', 'weiter')).called(1);
      verify(() => mockCooldownManager.markSent()).called(1);
    });

    test('handles SMS send failure gracefully', () async {
      // Arrange
      when(() => mockSettingsRepository.getSettings()).thenAnswer(
        (_) async => const AppSettings(
          isAppEnabled: true,
          isSpeedBasedEnabled: true,
          speedThresholdMbps: 5.0,
        ),
      );
      when(() => mockCooldownManager.canSend).thenReturn(true);
      when(() => mockSmsService.hasPermission()).thenAnswer((_) async => true);
      when(
        () => mockSmsService.sendSms(any(), any()),
      ).thenAnswer((_) async => SmsSendResult.error);
      when(
        () => mockRenewalRepository.saveEvent(any()),
      ).thenAnswer((_) async {});

      // Act
      final result = await useCase.execute(
        trigger: RenewalTrigger.speedBased,
        currentSpeedMbps: 2.0,
      );

      // Assert
      expect(result.outcome, EventOutcome.error);
      expect(result.message, contains('Failed'));
      // Cooldown should NOT be marked when SMS fails
      verifyNever(() => mockCooldownManager.markSent());
    });
  });
}
