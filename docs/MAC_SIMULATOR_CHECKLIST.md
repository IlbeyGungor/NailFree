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

Open `ios/Runner.xcworkspace` in Xcode after installing the pods. Select a local development team and signing identities for Runner and the widget extension before running on a physical device. Use the existing Xcode project so the native bridges, localization resources, widget and privacy manifest retain their target membership.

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

## 4. NailFree acceptance on iOS

The items below are manual checks. Record the device, OS, build identifier and outcome beside each check. Use a physical iPhone for camera, Lock Screen, haptics, and production-like sandbox StoreKit behavior. Use the local StoreKit configuration or an Apple sandbox tester. Avoid real purchases.

### Onboarding and personalization

- [ ] Start fresh, see the paid-program disclosure, move backward and forward, and resume the same step after force-quitting while offline.
- [ ] Exercise the no-estimate branch, approximate ranges, explicit counts, multiple triggers, optional injuries, optional photos, and all hand-map answer modes. Confirm an episode estimate of five shows an approximate weekly value of 35.
- [ ] Verify the growth reference at 0, 7, 14, 30, 60 and 90 days. At 30 days the unrounded value is about 3.42 mm. Its label must describe a study average.
- [ ] Run through automatic, texture, stress, boredom, concentration, mixed, unknown, and reduction-focused profiles. Verify that focus areas explain their source answers and the first activity matches.
- [ ] Complete the pre-paywall SOS without an actual urge. Verify the complete first daily activity is available in preview. Trigger care guidance and verify it is reachable without an entitlement.

### Photos and sharing

- [ ] Decline camera permission, cancel camera and import pickers, then enable camera and save left and right photos separately. Confirm prompts are requested only after choosing the feature.
- [ ] Import a large oriented image, a HEIC image and a photo with location metadata. Verify orientation, comparison slider, same-hand date order, framing guide, and presentation after relaunch.
- [ ] Exercise low storage and interrupted capture, deletion and export. Verify existing photos remain readable and invalid or partial output is cleaned up.
- [ ] Create 9:16, 1:1 and 4:5 comparisons and play the exported timelapse. Verify chronological ordering, truthful dates, approved content only, no unexpected audio, and no embedded location or other source EXIF.
- [ ] Cancel the share preview and native sheet. Verify nothing is sent or saved to Photos automatically. Test iPad share presentation if the app targets iPad.
- [ ] Verify the photo storage directory is excluded from device backups and protected by the declared iOS file-protection class. Delete photos and all user data, then relaunch and confirm that private media, temporary exports and records are gone.
- [ ] Share photo-free milestones, the challenge and support guide. Confirm entitlement-gated promotions stay hidden when unconfigured, and check eligible and dismissed placements if a catalog is configured.

### Tracking, accessibility and reminders

- [ ] Open Urge SOS from the dashboard or widget. Try 30-second, 1-minute and 2-minute sessions, cancellation and foreground/background transitions. Check reduced motion and opt-in haptics.
- [ ] Log a bite, a noticed urge, an alternate response, uncertainty, a confirmed bite-free day and a skipped day. Verify skips are not counted as bite-free, historical progress survives a setback, and local-day behavior holds across midnight and a time-zone change.
- [ ] Record finger-specific and trigger entries, then check insights against actual logged data. Review day activity completion and 30-, 60- and 90-day progression.
- [ ] On iOS 26, verify contextual AlarmKit authorization, scheduling and cancellation. On iOS 17–25, verify notification authorization and fallback scheduling. Confirm neutral Lock Screen content by default and correct delivery after a time-zone change.
- [ ] With VoiceOver and the largest appropriate Dynamic Type size, navigate the hand map, evidence charts, payer actions, photo comparison, SOS controls and disclaimer resources. Verify reduced motion, accessible contrast, and content scrollability.
- [ ] Check cold launches and iOS 18+ dark and tinted icons. Verify Light and 3 AM OLED Dark, plus System language changes for English, German, Spanish, French and Turkish. Check that localized education follows the same selection as UI labels.

### Entitlements and review

- [ ] In the local StoreKit scheme, exercise purchase, pending, cancellation, restore, grace period, expiry and revocation. Verify access changes only after verified entitlements, and a verified current subscription remains usable when offline.
- [ ] In Apple sandbox, verify assigned product IDs, localized store prices and management UI, restore from a clean install and clear billing language. Test absent product configuration separately.
- [ ] Verify review request eligibility only follows calm program completion. Verify no prompts occur at startup, in onboarding, on paywall, in SOS, during injury guidance or immediately after a setback. Apple may suppress the visible review sheet.
- [ ] Verify approved privacy and support URLs, current screenshot states and exact review notes before App Store submission.
