# App Build Log

> NailFree engineering and verification record. Dates use the project chat calendar.

## 1. Project Summary & Goals
- **App Name:** NailFree — Stop Nail Biting
- **Target Platforms:** iOS 17+ (with iOS 26 `AlarmKit` & Liquid Glass support)
- **Offline-First:** 100% local persistence (no backend server required)
- **Supported Locales:** `en`, `de`, `es`, `fr`, `tr`

## 2. Architecture & Data Schema Decisions
- **State Management:** `flutter_riverpod`
- **Local Database:** `drift` (`lib/core/database/app_database.dart` — starter `Alarms` and NailFree `HabitEvents` tables)
- **Preferences:** `shared_preferences` (`lib/core/preferences/preferences_service.dart`)
- **Navigation:** Cupertino page routes, with the premium dashboard behind entitlement checks

## 3. Feature Changelog & Modified Files
| Step | Date | Summary | Key Files |
| :--- | :--- | :--- | :--- |
| 1 | 2026-12-05 | Initialized NailFree from starter d803b31. Started research, personalization, onboarding, core features, media and StoreKit workstreams. | `docs/BUILD_LOG.md` |
| Personalization | 2026-12-05 | Added offline profiles, five-language activities for days 1–90, study citations and persona tests. The isolated program quality gate passed localization, formatting, analysis and all 14 tests. | `lib/features/program/`, `test/program_test.dart`, `docs/PERSONALIZATION_AND_EVIDENCE.md` |
| Onboarding | 2026-12-05 | Added 21 localized pre-paywall screens with saved answers and position, optional photo and 30-second practice, accessible hand selection, adaptive weekly estimates and research-backed plan preview. | `lib/features/onboarding/`, `lib/l10n/app_*.arb`, `test/onboarding_test.dart` |
| Practice and tracking | 2026-12-05 | Implemented the premium dashboard, SOS timer, daily activities, weekly practice goals, check-ins, trigger history, finger notes and photo links, favorites and if–then plans. Migrated the starter database to schema v2 while preserving existing alarms. | `lib/features/journey/`, `lib/core/database/app_database.dart`, `test/journey_test.dart` |
| Integration | 2026-12-05 | Connected onboarding, verified access, dashboard, private photos, settings and local events. Added Xcode project, dark launch assets, iOS 18 RGB icons, AlarmKit scheduling and the practice widget. | `lib/main.dart`, `lib/app/`, `ios/` |
| Research | 2026-12-05 | Reviewed competitors, public clinical references and available sibling repositories. Drafted five-locale metadata and outlined gated growth campaigns. | `docs/PRODUCT_RESEARCH.md`, `docs/APP_STORE_METADATA.md`, `docs/GROWTH_CONFIGURATION.md` |
| Photo and sharing | 2026-12-05 | Added protected local images, comparison and timed exports, photo-free milestone cards, shareable challenge and support text. | `docs/PHOTO_PROCESSING.md`, `lib/features/photos/`, `lib/features/growth/` |
| Verification | 2026-12-05 | Full verification passed on Flutter 3.50.2 and Dart 3.14.2. Captured four onboarding views and a growth-slider recording. Native device verification remains pending. | `docs/qa/`, `docs/REPO_MAP.md` |
| Brand integration | 2026-12-06 | Derived transparent light and dark assets from the user’s shield and wordmark references. Applied them to onboarding, the paywall and the dashboard. Updated the iOS launch mark and all launcher icons. | `assets/brand/`, `lib/app/nailfree_logo.dart`, `ios/Runner/Assets.xcassets/`, `android/app/src/main/res/` |
| Paywall layout | 2026-12-07 | Grouped subscription actions and legal links into separate rows. Moved retry into the product-loading message and plan preview next to the personalized plan. | `lib/features/paywall/nailfree_paywall.dart` |
| StoreKit test catalog | 2026-12-07 | Aligned the subscription-group localization field and test catalog metadata with the existing StoreKit fixture format. Added debug output for requested, returned and accepted products, and for native channel errors. | `ios/Runner/Products.storekit`, `lib/features/paywall/nailfree_paywall.dart` |
| Paywall pricing and presentation | 2026-12-08 | Set local StoreKit prices to USD 2.99 monthly and 14.99 annually. Added localized plan cards, a separate purchase action, and a quieter billing disclosure. | `ios/Runner/Products.storekit`, `lib/features/paywall/nailfree_paywall.dart` |
| Interface refresh | 2026-12-09 | Added bottom navigation and a seven-question default quiz. Refined premium pricing, progress cards, the hand map, finger tracking, and grouped settings. Kept the research cards in the tools area. | `lib/features/journey/`, `lib/features/onboarding/`, `lib/features/paywall/`, `lib/app/nailfree_settings.dart` |

## 4. Native iOS Changes (AlarmKit / StoreKit 2 / Info.plist)
- `ios/Runner/AlarmKitBridge.swift` — `com.app.alarmkit/methods` & `events` with `#if canImport(AlarmKit)` (`@available(iOS 26.0, *)`) and `UNUserNotificationCenter` fallback (including weekday repeats & countdowns).
- `ios/Runner/StoreKit2Bridge.swift` — `com.app.storekit2/methods` with `Transaction.updates` listener, `getActiveEntitlements`, and `Products.storekit`.
- `ios/Runner/Info.plist` & `ios/Runner/{en,de,es,fr,tr}.lproj/InfoPlist.strings` — Localized `NSAlarmKitUsageDescription` + `NSSupportsLiveActivities`.

## 5. Localization Status
- Validated 372 ARB keys across English, German, Spanish, French and Turkish, with localized iOS permission prompts. System mode locale negotiation and Turkish reference formatting have automated coverage.

## 6. QA & CI Verification
- `bash scripts/verify.sh` passed localization, format checks, static analysis and all 39 tests, then regenerated the repository map.
- Parsed Xcode project references, plists and storyboard XML. Verified all three 1024 × 1024 AppIcon variants are RGB.
- This environment lacks `gdocs`. This Markdown file is the build record.

## 7. Mac Simulator Verification Status
- iOS compilation, signing and simulator/device checks are pending. See [the Mac checklist](MAC_SIMULATOR_CHECKLIST.md) and [the QA report](qa/README.md). No App Store Connect action or real purchase was performed.
