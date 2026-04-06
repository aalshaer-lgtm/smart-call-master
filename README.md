# Smart Call Master

Bilingual (English/Arabic) Caller ID & Announcer app built with Flutter.

## Features

- **Caller Name Announcement** — Speaks the caller's name using TTS when a call comes in
- **Automatic Language Detection** — Detects Arabic vs English names and sets TTS locale accordingly
- **Digit-by-Digit Number Announcement** — Unknown numbers are announced one digit at a time
- **System Overlay** — Displays a large caller photo and name over the native call screen
- **Background Foreground Service** — Keeps listening for calls even when app is in background
- **Customizable Voice** — Adjust pitch and speech rate
- **Customizable Display** — Font size, circle/fullscreen photo mode, circle size
- **RTL Support** — Full Arabic interface with right-to-left layout
- **Auto-restart on Boot** — Service restarts after device reboot

## Permissions

| Permission | Purpose |
|---|---|
| `READ_PHONE_STATE` | Detect incoming calls |
| `READ_CALL_LOG` | Read call history |
| `READ_CONTACTS` | Look up caller names |
| `SYSTEM_ALERT_WINDOW` | Show overlay on call screen |
| `FOREGROUND_SERVICE` | Background call listening |
| `RECEIVE_BOOT_COMPLETED` | Auto-restart after reboot |
| `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` | Prevent OS from killing service |

## Build

```bash
flutter pub get
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Architecture

```
lib/
├── main.dart                  # App entry point & routing
├── providers/
│   └── app_provider.dart      # State management (Provider)
├── screens/
│   ├── dashboard_screen.dart  # Main screen with service toggle & test calls
│   ├── permissions_screen.dart # Permission grant flow
│   └── settings_screen.dart   # Voice & display settings
├── services/
│   ├── call_service.dart      # Native bridge (MethodChannel/EventChannel)
│   ├── tts_service.dart       # TTS engine with language detection
│   └── translations.dart      # EN/AR translations
└── widgets/
    └── call_overlay.dart      # Full-screen incoming call overlay UI

android/.../kotlin/
├── MainActivity.kt            # Flutter MethodChannel/EventChannel host
├── CallListenerService.kt     # Foreground service + BroadcastReceiver
└── BootReceiver.kt            # Re-starts service after boot
```
