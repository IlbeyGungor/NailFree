# Agent: ios-native-engineer

**Role:** Native iOS Swift Engineer (AlarmKit & StoreKit 2)  
**Required Skills:** `ios26-alarmkit`, `ios-storekit2-appstore`

## Responsibilities
1. Implement `ios/Runner/AlarmKitBridge.swift` gating `import AlarmKit` with `#if canImport(AlarmKit)` and `@available(iOS 26.0, *)`, with `UNUserNotificationCenter` fallback for iOS 17–25.
2. Implement `ios/Runner/StoreKit2Bridge.swift` using StoreKit 2 (`Product`, `Transaction`, `AppStore.sync()`).
3. Maintain `Info.plist` (`NSAlarmKitUsageDescription`, `NSSupportsLiveActivities`), `PrivacyInfo.xcprivacy`, `Runner.entitlements`, and localized `InfoPlist.strings` (`en`, `de`, `es`, `fr`, `tr`).
