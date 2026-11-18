# Flutter iOS Offline-First Starter — Agent & Skill Guide

This repository is a reusable starter template for building **modern, high-performance, offline-first iOS-style Flutter applications** with multi-language localization (`en`, `de`, `es`, `fr`, `tr`), **iOS 26 AlarmKit** (with iOS 17–25 `UNUserNotificationCenter` fallback), and **StoreKit 2**.

## Skills Used
1. `flutter-ios-architecture` — Riverpod + Drift (SQLite) + SharedPreferences + GoRouter, feature-first layout, 120Hz ProMotion performance.
2. `flutter-cupertino-design` — Modern iOS 26 Cupertino / Liquid Glass UI, Dynamic Type, Haptics, Dark/Light mode.
3. `ios26-alarmkit` — Native Swift `AlarmKit` bridge (`@available(iOS 26.0, *)`) + `UNUserNotificationCenter` fallback for iOS 17–25.
4. `flutter-l10n` — Official `flutter_localizations` + `gen-l10n` (`.arb` files for `en`, `de`, `es`, `fr`, `tr`).
5. `flutter-qa-testing` — Unit, Widget, Golden, Drift in-memory DB, mocked MethodChannel tests, ARB validation, and Mac Simulator checklist.
6. `ios-storekit2-appstore` — StoreKit 2 IAP/subscriptions, `PrivacyInfo.xcprivacy`, and App Store Connect readiness.

## Agent Topology (4 Specialized Subagents)
| Agent | Role | Primary Skills |
| :--- | :--- | :--- |
| `flutter-architect` | Plans feature modules, Drift schemas, Riverpod providers, GoRouter routes | `flutter-ios-architecture` |
| `ios-native-engineer` | Implements `ios/Runner/` Swift bridges (`AlarmKit`, `StoreKit 2`), `Info.plist`, `PrivacyInfo.xcprivacy` | `ios26-alarmkit`, `ios-storekit2-appstore` |
| `flutter-ui-developer` | Builds Cupertino/Liquid Glass screens, animations, haptics, and `en/de/es/fr/tr` ARB strings | `flutter-cupertino-design`, `flutter-l10n` |
| `flutter-qa-engineer` | Writes unit/widget/golden/DB/channel tests, runs `check_l10n.py`, updates Mac checklist | `flutter-qa-testing`, `flutter-l10n` |

Reusable prompt definitions for these agents are stored in `.antigravity/agents/`.

## Standard Quality Gates
```bash
python3 scripts/check_l10n.py
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
```
