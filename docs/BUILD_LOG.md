# App Build Log

> Living development log automatically initialized at Step 1 and updated at every milestone by `flutter-doc-chronicler`.

## 1. Project Summary & Goals
- **App Name:** Flutter iOS Starter (Template)
- **Target Platforms:** iOS 17+ (with iOS 26 `AlarmKit` & Liquid Glass support)
- **Offline-First:** 100% local persistence (no backend server required)
- **Supported Locales:** `en`, `de`, `es`, `fr`, `tr`

## 2. Architecture & Data Schema Decisions
- **State Management:** `flutter_riverpod`
- **Local Database:** `drift` (`lib/core/database/app_database.dart` — `Alarms` table)
- **Preferences:** `shared_preferences` (`lib/core/preferences/preferences_service.dart`)
- **Navigation:** `go_router` (`CupertinoPage` transitions)

## 3. Feature Changelog & Modified Files
| Step | Date | Summary | Key Files |
| :--- | :--- | :--- | :--- |
| Step 0 | 2026-11-18 | Template initialized with Riverpod, Drift, iOS 26 AlarmKit (iOS 17+ fallback), StoreKit 2, 5-language l10n, CI, and cloud env setup | `lib/`, `ios/Runner/`, `.github/workflows/flutter_ci.yml`, `.agents/environment.json` |

## 4. Native iOS Changes (AlarmKit / StoreKit 2 / Info.plist)
- `ios/Runner/AlarmKitBridge.swift` — `com.app.alarmkit/methods` & `events` with `#if canImport(AlarmKit)` (`@available(iOS 26.0, *)`) and `UNUserNotificationCenter` fallback (including weekday repeats & countdowns).
- `ios/Runner/StoreKit2Bridge.swift` — `com.app.storekit2/methods` with `Transaction.updates` listener, `getActiveEntitlements`, and `Products.storekit`.
- `ios/Runner/Info.plist` & `ios/Runner/{en,de,es,fr,tr}.lproj/InfoPlist.strings` — Localized `NSAlarmKitUsageDescription` + `NSSupportsLiveActivities`.

## 5. Localization Status (`en`, `de`, `es`, `fr`, `tr`)
- `python3 scripts/check_l10n.py`: **PASSED** (7 ARB keys + 5 `InfoPlist.strings`).

## 6. QA & CI Verification
- `flutter analyze --fatal-infos`: **No issues found**
- `flutter test`: **7/7 passed**
- GitHub Actions CI: **Passing**

## 7. Mac Simulator Verification Status
- Pending initial `flutter create --platforms=ios .` + Simulator run on Mac (`docs/MAC_SIMULATOR_CHECKLIST.md`).
