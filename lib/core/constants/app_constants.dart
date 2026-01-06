/// Application-wide constants for O2 auto-renewal functionality.
///
/// These constants define default values for SMS messaging, speed thresholds,
/// and timing configurations. All values are extracted from the original
/// Kotlin implementations to ensure consistent behavior.
library;

/// Default O2 service number for renewal requests.
const String kDefaultPhoneNumber = '80112';

/// Default renewal message to send to O2.
const String kDefaultRenewalMessage = 'weiter';

/// Default speed threshold in Mbps below which renewal is triggered.
const double kDefaultSpeedThresholdMbps = 5.0;

/// Default interval between speed checks in seconds.
const int kDefaultCheckIntervalSeconds = 15;

/// Default cooldown period between SMS sends in milliseconds.
const int kDefaultCooldownMs = 60000;

/// Size of the speed test download in bytes (5MB).
const int kSpeedTestBytes = 5000000;

/// Speed test URL (Cloudflare).
const String kSpeedTestUrl =
    'https://speed.cloudflare.com/__down?bytes=$kSpeedTestBytes';

/// O2 renewal trigger phrases (German).
/// When these phrases are detected in incoming SMS, the app triggers renewal.
const Set<String> kRenewalTriggerPhrases = {
  'du hast dein aktiviertes highspeed-datenvolumen verbraucht',
  'du hast 80% deines aktivierten highspeed-datenvolumens verbraucht',
};

/// O2 renewal confirmation phrases (German).
/// These phrases indicate successful renewal.
const Set<String> kRenewalConfirmationPhrases = {
  'das zusatzvolumen wurde erfolgreich aktiviert',
};

/// Platform channel names for native communication.
const String kSmsMethodChannel =
    'com.example.internet_on_demand_auto_renew/sms';
const String kSmsEventChannel =
    'com.example.internet_on_demand_auto_renew/sms_receiver';
const String kSpeedMethodChannel =
    'com.example.internet_on_demand_auto_renew/speed';
const String kSpeedEventChannel =
    'com.example.internet_on_demand_auto_renew/speed_events';
