# Flutter iOS Offline-First Starter — Agent & Skill Guide

This repository is a reusable starter template for building **modern, high-performance, offline-first iOS-style Flutter applications** with multi-language localization (`en`, `de`, `es`, `fr`, `tr`), **iOS 26 AlarmKit** (with iOS 17–25 `UNUserNotificationCenter` fallback), and **StoreKit 2**.

## Skills Used
1. `flutter-ios-architecture` — Riverpod + Drift (SQLite) + SharedPreferences + GoRouter, feature-first layout, 120Hz ProMotion performance.
2. `flutter-cupertino-design` — Modern iOS 26 Cupertino / Liquid Glass UI, Dynamic Type, Haptics, Dark/Light mode.
3. `ios26-alarmkit` — Native Swift `AlarmKit` bridge (`@available(iOS 26.0, *)`) + `UNUserNotificationCenter` fallback for iOS 17–25.
4. `flutter-l10n` — Official `flutter_localizations` + `gen-l10n` (`.arb` files for `en`, `de`, `es`, `fr`, `tr`).
5. `flutter-qa-testing` — Unit, Widget, Golden, Drift in-memory DB, mocked MethodChannel tests, ARB validation, and Mac Simulator checklist.
6. `ios-storekit2-appstore` — StoreKit 2 IAP/subscriptions, `PrivacyInfo.xcprivacy`, and App Store Connect readiness.
7. `app-build-chronicler` — Creates and continuously updates `docs/BUILD_LOG.md` and its synced Google Doc in Google Drive at every development step.
8. `flutter-token-efficiency` — Zero-token symbol index (`docs/REPO_MAP.md`) and compact single-command QA gate (`bash scripts/verify.sh`).
9. `app-store-connect-api` — Automated App Store Connect provisioning (ES256 JWT API, territory equalization, Offer Codes, `CHN` exclusion).
10. Store asset skills (when requested): `appstore-preview-designer`, `appstore-preview-validator`, `appstore-video-designer`, `appstore-video-validator`, `iphone-mockup-generator`, `iphone-mockup-validator`.

## Token & Speed Optimization Rules (MANDATORY)
1. **Read `docs/REPO_MAP.md` First:** Always inspect `docs/REPO_MAP.md` before scanning raw Dart/Swift directories. Run `python3 scripts/gen_repo_map.py` after adding new files.
2. **Single-Command Compact QA Gate:** Run `bash scripts/verify.sh` (or `bash scripts/verify.sh --quick` / `--test <file>`) instead of invoking separate verbose `check_l10n.py`, `dart format`, `flutter analyze`, and `flutter test` commands.
3. **Parallelize Multi-Territory API Calls:** When calling App Store Connect across ~174 territories, use `concurrent.futures.ThreadPoolExecutor(max_workers=8)`.
4. **Targeted File Reads:** Use `StartLine`/`EndLine` slices when reading large files; avoid re-reading files already in context.

## Strict App Store Connect Safety Rule (MANDATORY)
- **Never inspect, list (`GET /v1/apps`), modify, or run any operation on any other app in App Store Connect without explicit user approval.**
- Always exclude China Mainland (`CHN`, leaving `174` territories) by default unless explicitly instructed otherwise.
- Never print, log, or commit `.p8` private keys; remind the user to revoke/rotate the API key once setup is complete.

## iOS Production Defaults (Built-In Guardrails)
- **System Locale Resolution:** When `"System"` locale is selected (`preferredLocaleCode == null`), resolve `WidgetsBinding.instance.platformDispatcher.locales` across supported locales (`en`, `de`, `es`, `fr`, `tr`) for content packs as well as `AppLocalizations`.
- **Dark Mode Launch & Icons:** Configure `LaunchBackground.colorset` (`#0F1512` dark / light bg) + dark `LaunchImage` to prevent 3 AM white flashes, and include iOS 18 `dark` & `tinted` `1024x1024` `AppIcon.appiconset` variants (strictly RGB, zero alpha).
- **Calm-Completion App Review (`AppStore.requestReview`):** Only trigger after calm milestone completions (e.g., Day 3+); never during SOS/distress/high-intensity/safety-flagged/onboarding/paywall flows.

## Agent Topology (5 Specialized Subagents)
| Agent | Role | Primary Skills |
| :--- | :--- | :--- |
| `flutter-architect` | Plans feature modules, Drift schemas, Riverpod providers, GoRouter routes | `flutter-ios-architecture`, `flutter-token-efficiency` |
| `ios-native-engineer` | Implements `ios/Runner/` Swift bridges (`AlarmKit`, `StoreKit 2`), `Info.plist`, `PrivacyInfo.xcprivacy` | `ios26-alarmkit`, `ios-storekit2-appstore` |
| `flutter-ui-developer` | Builds Cupertino/Liquid Glass screens, animations, haptics, and `en/de/es/fr/tr` ARB strings | `flutter-cupertino-design`, `flutter-l10n` |
| `flutter-qa-engineer` | Writes unit/widget/golden/DB/channel tests, runs `bash scripts/verify.sh`, updates Mac checklist | `flutter-qa-testing`, `flutter-l10n`, `flutter-token-efficiency` |
| `flutter-doc-chronicler` | Initializes `docs/BUILD_LOG.md` + Google Doc on Step 1 and updates both at every subsequent step | `app-build-chronicler`, `gdrive` |

Reusable prompt definitions for these agents are stored in `.antigravity/agents/`.

## Mandatory Living Documentation Workflow
1. **First Step of Any New App:** Invoke `flutter-doc-chronicler` (following `app-build-chronicler`) to initialize `docs/BUILD_LOG.md` with the new app's summary, goals, and initial architecture, and sync it to a Google Doc via `bash scripts/sync_build_log.sh` (creating `.antigravity/drive_doc.json`).
2. **Every Subsequent Step / Milestone:** After any feature implementation, schema change, iOS native edit, l10n update, or QA pass, update `docs/BUILD_LOG.md` and run `bash scripts/sync_build_log.sh` so the Google Doc always reflects the latest state without creating duplicates.

## Cloud VM Auto-Setup
- `.agents/environment.json` runs `bash scripts/setup_cloud_env.sh` automatically on new cloud VMs to install Flutter SDK, run `flutter pub get`, `flutter gen-l10n`, `dart run build_runner build`, `python3 scripts/check_l10n.py`, and `python3 scripts/gen_repo_map.py`.

## Standard Quality Gates
```bash
bash scripts/verify.sh
```

## NailFree GitHub Delivery

After completing and verifying changes to NailFree, commit the relevant files and push to the `main` branch at `https://github.com/IlbeyGungor/NailFree.git`. Check the remote URL before pushing. Use a normal fast-forward push and preserve unrelated changes. Confirm successful delivery briefly in the final response.
