# Mac iOS Simulator & Device Verification Checklist

Run these steps on your local Mac after pulling changes from GitHub:

## 1. Sync, Codegen & Dependencies
```bash
git pull
flutter pub get
flutter gen-l10n
dart run build_runner build --delete-conflicting-outputs
cd ios && pod install && cd ..
```

> **First-time Xcode setup:** If `ios/Runner.xcodeproj` does not exist yet in a fresh clone, run `flutter create --platforms=ios .` (do not overwrite `AppDelegate.swift`, `Info.plist`, `Podfile`, or Swift bridges) and add `AlarmKitBridge.swift`, `StoreKit2Bridge.swift`, `PrivacyInfo.xcprivacy`, and `Products.storekit` to the `Runner` target in Xcode.

## 2. Run on iOS Simulator
```bash
flutter run
```

## 3. Functional & Visual Checks
- [ ] **AlarmKit (iOS 26+ Simulator/Device):**
  - [ ] Permission dialog displays localized `NSAlarmKitUsageDescription`.
  - [ ] Scheduling an alarm triggers system AlarmKit UI / Lock Screen / Dynamic Island.
  - [ ] Snooze, weekday repeat, countdown, and cancel actions update Flutter state cleanly.
- [ ] **Fallback (iOS 17–25 Simulator, if testing older OS):**
  - [ ] `getCapabilities()` reports `supportsAlarmKit: false`.
  - [ ] Scheduling falls back to `UNUserNotificationCenter` local notifications (including weekday repeats).
- [ ] **StoreKit 2 (with `Products.storekit` scheme config in Xcode):**
  - [ ] Product prices load with localized currency (`displayPrice`).
  - [ ] Purchase (`purchased`, `pending`, `cancelled`), `getActiveEntitlements`, and Restore Purchases update cached entitlement state.
- [ ] **UI & Localization:**
  - [ ] Light Mode & Dark Mode contrast and Liquid Glass surfaces look crisp.
  - [ ] Test all 5 locales (`en`, `de`, `es`, `fr`, `tr`) for text truncation/overflow.
  - [ ] Verify 120Hz smooth scrolling and haptic feedback on physical iPhone.
