---
name: flutter-qa-testing
description: Automated testing and quality gates for offline-first Flutter iOS apps including unit tests, widget tests, golden tests, Drift in-memory DB tests, AlarmKit/StoreKit mock channel tests, ARB validation, and Mac Simulator checklists. Use when writing tests, reviewing PRs, or verifying app stability.
---
# Flutter QA & Testing Skill

## Quality Gates (Must Pass Before Pushing)
1. **Static Analysis:** `flutter analyze --fatal-infos` (or `dart analyze`) with zero warnings/errors.
2. **Formatting:** `dart format --output=none --set-exit-if-changed .`
3. **Localization Parity:** `python3 scripts/check_l10n.py` passes with 0 missing keys or placeholder mismatches across `en`, `de`, `es`, `fr`, `tr`.
4. **Unit & Widget Tests:** `flutter test` passes 100%.

## Test Coverage Standards
- **Domain & Controllers:** Unit test Riverpod `Notifier` / `AsyncNotifier` state transitions using `ProviderContainer` with overrides.
- **Database (Drift):** Use `NativeDatabase.memory()` in tests to verify CRUD, streams, and schema migrations without touching disk.
- **Platform Channels (AlarmKit & StoreKit 2):** Mock `MethodChannel` via `TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler` to test both iOS 26 AlarmKit and iOS 17–25 fallback paths.
- **Widget & Golden Tests:**
  - Test key screens in both Light and Dark mode, and at least `en` and `de`/`tr` (longest/accented strings) to catch overflows.
  - Use `matchesGoldenFile` for critical UI components; update goldens intentionally with `flutter test --update-goldens`.

## Mac iOS Simulator Verification Checklist
Since iOS Simulator & Xcode run on the user's local Mac, every feature PR/milestone must include an updated checklist in `docs/MAC_SIMULATOR_CHECKLIST.md` covering:
- `git pull && flutter pub get && cd ios && pod install && cd ..`
- Launch on iOS Simulator (iOS 26+ for AlarmKit, and iOS 17/18 for fallback if available)
- Verify permission prompt (`NSAlarmKitUsageDescription`)
- Verify alarm scheduling, countdown/Live Activity, Dark/Light mode, and locale switching (`en`, `de`, `es`, `fr`, `tr`).