# SafeDeaf Alert

A Flutter & Android accessibility app that converts emergency sounds (**alarms**, **sirens**, **doorbells**, and **baby cries**) into **strong vibrations** and **high-contrast flashing alerts**, with a **one-gesture SOS message** for emergencies.

## Features
- **Live Sound Monitoring** via Android `AudioRecord` with adjustable sensitivity and real-time level meter.
- **4 Core Sound Profiles** — Alarm, Siren, Doorbell, and Baby Cry — each with a distinct vibration waveform, color, icon, and flash cadence.
- **Full-Screen Flashing Alert Overlay** with camera LED torch strobe and a giant **I'M SAFE • DISMISS** button.
- **One-Gesture SOS** via hold button, double-tap card, or shake phone, with a 3-second cancellable countdown and SMS intent (including optional GPS location link).
- **Alert History** with timestamped events, summary counts (Total / Sounds / SOS), and filter chips.
- **Wearable Ready** — high-contrast alerts mirror cleanly to paired smartwatches via phone notifications.

## Project Layout
- `lib/core/` — App constants and defaults
- `lib/models/` — Sound profiles, alert events, and SOS settings
- `lib/providers/` — `AlertController` state coordinator
- `lib/screens/` — Monitor, History, Settings, Alert Overlay, and SOS Countdown Overlay
- `lib/services/` — Native Android hardware bridge and `SharedPreferences` storage
- `lib/widgets/` — Reusable UI cards, badges, tiles, and section titles
- `lib/utils/` — Timestamp, level, and frequency formatters
- `android/.../MainActivity.kt` — Native Android platform channels (vibration, torch, mic, shake, SMS)

## Development
```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
