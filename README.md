# Flutter iOS Starter

Offline-first, modern iOS 26 Cupertino Flutter template with:
- **Architecture:** Riverpod + Drift (SQLite) + SharedPreferences + GoRouter
- **Design:** Modern iOS 26 Cupertino / Liquid Glass aesthetics
- **Native iOS:** iOS 26 `AlarmKit` bridge with iOS 17–25 `UNUserNotificationCenter` fallback + `StoreKit 2`
- **Localization:** English (`en`), German (`de`), Spanish (`es`), French (`fr`), Turkish (`tr`)
- **QA & CI:** `scripts/check_l10n.py`, `flutter analyze`, `flutter test`, and GitHub Actions CI

## Mac Quick Start
```bash
git clone https://github.com/IlbeyGungor/flutter-ios-starter.git
cd flutter-ios-starter
flutter pub get
flutter gen-l10n
flutter run
```
See [AGENTS.md](AGENTS.md) for the agent & skill architecture and [docs/MAC_SIMULATOR_CHECKLIST.md](docs/MAC_SIMULATOR_CHECKLIST.md) for iOS Simulator verification.
