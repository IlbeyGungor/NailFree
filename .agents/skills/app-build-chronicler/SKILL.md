---
name: app-build-chronicler
description: Maintains a living build log (docs/BUILD_LOG.md) and syncs it in-place to a Google Doc in Google Drive across every step of building a Flutter iOS app. Use at step 1 of any new app to initialize the log, and after every feature, architecture change, native iOS change, l10n update, or QA run to update it.
---
# App Build Chronicler Skill

## Purpose
Ensure every Flutter iOS app built from this template has an always-up-to-date engineering & product build log both in Git (`docs/BUILD_LOG.md`) and as a live Google Doc in Google Drive.

## Required Document Sections (`docs/BUILD_LOG.md`)
1. **Project Summary & Goals** (app name, core purpose, iOS 17+ / iOS 26 AlarmKit scope, offline-first guarantee, 5 locales)
2. **Architecture & Data Schema Decisions** (Riverpod providers, Drift tables/migrations, SharedPreferences keys, GoRouter routes)
3. **Feature Changelog & Modified Files** (table with Step #, Date, Summary, Key Files)
4. **Native iOS Changes** (`AlarmKitBridge.swift`, `StoreKit2Bridge.swift`, `Info.plist`, `PrivacyInfo.xcprivacy`, `Products.storekit`)
5. **Localization Status** (`en`, `de`, `es`, `fr`, `tr` parity via `scripts/check_l10n.py`)
6. **QA & CI Verification** (`flutter analyze --fatal-infos`, `flutter test`, GitHub Actions status)
7. **Mac Simulator Verification Status** (checklist sync with `docs/MAC_SIMULATOR_CHECKLIST.md`)

## Workflow
### Step 1: Initialize on First Step of a New App
1. Write/reset `docs/BUILD_LOG.md` with Section 1–7 populated for the new app.
2. Ensure no stale `.antigravity/drive_doc.json` from the starter template remains if this is a brand-new app repo (`rm -f .antigravity/drive_doc.json` when starting a new app).
3. Run `bash scripts/sync_build_log.sh` to create the project's Google Drive folder and Google Doc, saving `folder_id`, `doc_id`, `doc_title`, and `doc_url` in `.antigravity/drive_doc.json`.

### Step N: Update After Every Milestone
1. Update the relevant sections and append a new row to the **Feature Changelog & Modified Files** table in `docs/BUILD_LOG.md`.
2. Run `bash scripts/sync_build_log.sh` — it reads `doc_id` from `.antigravity/drive_doc.json` and updates the **exact same Google Doc in-place** (`gdrive mutate update`) without creating duplicates.
3. If `gdocs` CLI is connected in the active session and fine-grained formatting is needed, prefer keeping `docs/BUILD_LOG.md` as the source of truth and syncing via `scripts/sync_build_log.sh` so Git and Google Drive never diverge.