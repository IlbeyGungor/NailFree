---
name: flutter-l10n
description: Multi-language localization workflow for Flutter using flutter_localizations and gen-l10n (.arb files) supporting English (en), German (de), Spanish (es), French (fr), and Turkish (tr). Use when adding UI text, configuring l10n, translating ARB files, or validating translation completeness.
---
# Flutter Localization (EN, DE, ES, FR, TR)

## Standard Setup
- **Packages:** `flutter_localizations` (SDK) and `intl`.
- **Config (`l10n.yaml`):**
  ```yaml
  arb-dir: lib/l10n
  template-arb-file: app_en.arb
  output-localization-file: app_localizations.dart
  nullable-getter: false
  ```
- **Import (Flutter 3.32+):** Import directly from `lib/l10n/app_localizations.dart` (do NOT use the removed `package:flutter_gen/gen_l10n/app_localizations.dart` synthetic package).
- **Supported Locales (all 5 required):**
  - `en` (English — template/source of truth)
  - `de` (German / Deutsch)
  - `es` (Spanish / Español)
  - `fr` (French / Français)
  - `tr` (Turkish / Türkçe)

## Rules for Every Screen & Feature
1. **Zero hardcoded UI strings:** Every user-visible label, button, dialog, error message, and AlarmKit notification title must come from `AppLocalizations.of(context)`.
2. **Descriptive keys & metadata:** Every key in `app_en.arb` should have `@key` metadata describing context and placeholders (e.g., `{count}`, `{time}`).
3. **ICU Pluralization & Formatting:**
   - Use ICU `{count, plural, =0{...} =1{...} other{...}}` for counts.
   - Use `DateFormat` / `NumberFormat` from `intl` with `Localizations.localeOf(context).toLanguageTag()` for dates, times, and numbers.
4. **Layout resilience:** German (`de`) and French (`fr`) strings are often 20–35% longer than English. Design buttons, tabs, and list tiles to wrap or scale cleanly without overflow.
5. **Validation:** Always run `python3 scripts/check_l10n.py` to verify that `de`, `es`, `fr`, and `tr` contain 100% of the keys, non-empty values, matching `{placeholders}` from `app_en.arb`, and complete `ios/Runner/<lang>.lproj/InfoPlist.strings`.
6. **iOS Info.plist Localization:** Localize `NSAlarmKitUsageDescription` in `ios/Runner/<lang>.lproj/InfoPlist.strings` for all 5 languages (`en`, `de`, `es`, `fr`, `tr`).