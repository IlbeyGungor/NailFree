# Mac iOS Simulator & Device Verification Checklist

Run these steps on your local Mac after pulling changes from GitHub:

## 1. Sync & Dependencies
```bash
git pull
flutter pub get
flutter gen-l10n
cd ios && pod install && cd ..
```

## 2. Run on iOS Simulator
```bash
flutter run
```

## 3. Functional & Visual Checks
- [ ] **AlarmKit (iOS 26+ Simulator/Device):**
  - [ ] Permission dialog displays localized `NSAlarmKitUsageDescription`.
  - [ ] Scheduling an alarm triggers system AlarmKit UI / Lock Screen / Dynamic Island.
  - [ ] Snooze and cancel actions update Flutter state cleanly.
- [ ] **Fallback (iOS 17–25 Simulator, if testing older OS):**
  - [ ] `getCapabilities()` reports `supportsAlarmKit: false`.
  - [ ] Scheduling falls back to `UNUserNotificationCenter` local notifications.
- [ ] **StoreKit 2 (with `Products.storekit` scheme config in Xcode):**
  - [ ] Product prices load with localized currency (`displayPrice`).
  - [ ] Purchase and Restore Purchases update entitlement state.
- [ ] **UI & Localization:**
  - [ ] Light Mode & Dark Mode contrast and Liquid Glass surfaces look crisp.
  - [ ] Test all 5 locales (`en`, `de`, `es`, `fr`, `tr`) for text truncation/overflow.
  - [ ] Verify 120Hz smooth scrolling and haptic feedback on physical iPhone.
