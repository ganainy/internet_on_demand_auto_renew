# On-Demand Auto Renewal

A Flutter application that automatically manages mobile data package renewals based on speed monitoring and SMS detection.

## Features

- **Speed-based Renewal**: Automatically sends renewal SMS when internet speed drops below a configurable threshold
- **SMS-based Renewal**: Automatically responds to mobile operator data exhaustion notifications
- **Manual Renewal**: Send renewal requests manually at any time
- **Real-time Speed Monitoring**: Check current internet speed with visual indicators
- **Event History**: Track all renewal events and outcomes
- **Dark Mode Support**: Full dark theme support

## How It Works

1. **Speed Monitoring**: The app periodically checks your internet speed using Cloudflare's speed test
2. **Threshold Detection**: When speed falls below your configured threshold (default: 5 Mbps), it triggers a renewal
3. **SMS Sending**: Sends "renewal_text" to your mobile operator's service number to request additional data volume
4. **Cooldown Protection**: Prevents excessive SMS sending with a 60-second cooldown between renewals

## Requirements

- Android device with SMS capabilities
- Mobile contract with data renewal option via SMS
- SMS permissions granted to the app

## Permissions

- `SEND_SMS` - To send renewal requests
- `RECEIVE_SMS` - To detect mobile operator notification messages
- `READ_SMS` - To process incoming messages
- `READ_PHONE_STATE` - To check network state
- `INTERNET` - To perform speed tests
- `ACCESS_NETWORK_STATE` - To check connectivity

## Building

```bash
flutter pub get
flutter build apk --debug
```

## Installation

```bash
flutter install --debug
```

---

## ⚠️ Legal Disclaimer

**FOR EDUCATIONAL AND PERSONAL USE ONLY**

This application is provided "as is" without warranty of any kind, express or implied. The developer(s) assume no responsibility or liability for:

1. **Misuse or Abuse**: Any misuse, abuse, or unintended use of this application
2. **Carrier Charges**: Any SMS charges, data charges, or other fees incurred through the use of this application
3. **Service Disruption**: Any disruption to your mobile service or carrier account
4. **Terms of Service Violations**: Any violations of your carrier's terms of service



---
