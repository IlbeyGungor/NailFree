---
name: ios26-alarmkit
description: Integrate Apple's iOS 26 AlarmKit in Flutter via Swift MethodChannel/EventChannel with automatic UNUserNotificationCenter fallback for iOS 17-25. Use when implementing alarms, countdown timers, snooze/repeat schedules, Live Activities, or alarm permissions on iOS.
---
# iOS 26 AlarmKit + iOS 17+ Fallback Skill

## Overview
Apple's `AlarmKit` (introduced in iOS 26) provides system-level, prominent alarms, countdowns, Lock Screen / Dynamic Island Live Activities, and snooze/repeat handling that bypass Silent/Focus modes when authorized.
Because apps must support **iOS 17+**, all native Swift code MUST gate `AlarmKit` behind `#if canImport(AlarmKit)` and `@available(iOS 26.0, *)`, falling back cleanly to `UNUserNotificationCenter` on iOS 17–25.

## Required iOS Project Configuration
1. **Deployment Target:** Minimum iOS `17.0` in `ios/Podfile` (`platform :ios, '17.0'`) and Xcode `IPHONEOS_DEPLOYMENT_TARGET = 17.0`.
2. **Info.plist:**
   - `NSAlarmKitUsageDescription`: Clear user-facing reason why the app schedules alarms (localized via `InfoPlist.strings` for `en`, `de`, `es`, `fr`, `tr`).
   - `NSSupportsLiveActivities`: `YES` (if displaying AlarmKit countdowns/alarms on Lock Screen & Dynamic Island).
   - `UIBackgroundModes`: `audio` only if playing custom fallback audio; AlarmKit handles system alarm audio natively.

## Flutter <-> Swift Channel Contract
Use a single, well-typed `MethodChannel` (`com.app.alarmkit/methods`) and optional `EventChannel` (`com.app.alarmkit/events`) wrapped by a Dart `AlarmService` + Riverpod provider:

### Methods
- `getCapabilities()` -> `{ "supportsAlarmKit": bool, "iosVersion": string, "authorizationStatus": "notDetermined" | "authorized" | "denied" }`
- `requestAuthorization()` -> `bool`
  - iOS 26+: `AlarmManager.shared.requestAuthorization()`
  - iOS 17–25: `UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])`
- `scheduleAlarm(Map<String, dynamic> payload)` -> `String` (alarmId)
  - Payload: `id` (UUID string), `title` (localized string), `hour` (int), `minute` (int), `weekdays` (List<int> 1..7, empty = one-shot), `snoozeDurationSeconds` (int?), `soundName` (String?)
- `scheduleCountdown(Map<String, dynamic> payload)` -> `String` (alarmId)
  - Payload: `id`, `title`, `durationSeconds` (int)
- `cancelAlarm(String id)` -> `void`
- `cancelAllAlarms()` -> `void`
- `getScheduledAlarms()` -> `List<Map<String, dynamic>>`

## Implementation Rules
1. **Compile safety on older Xcodes / Linux:** Always guard `import AlarmKit` with `#if canImport(AlarmKit)` and `@available(iOS 26.0, *)`.
2. **Localized alarm labels:** Pass already-localized titles/button labels from Flutter `AppLocalizations` into `scheduleAlarm` so system alarm UI matches the user's selected language (`en`, `de`, `es`, `fr`, `tr`).
3. **Graceful degradation on iOS 17–25:** Inform the Dart layer via `getCapabilities()` whether `AlarmKit` is active so the UI can show a subtle hint if running on iOS < 26 (e.g., Focus mode / Silent switch caveat for `UNUserNotificationCenter`).
4. **Testing:** In Dart unit/widget tests, mock `MethodChannel` (`TestDefaultBinaryMessengerBinding`) so all alarm scheduling logic is 100% testable without macOS/iOS Simulator.