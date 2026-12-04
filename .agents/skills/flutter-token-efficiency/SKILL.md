---
name: flutter-token-efficiency
description: Token-efficient workflow for multi-locale Flutter iOS apps using docs/REPO_MAP.md (zero-token symbol index) and scripts/verify.sh (compact single-command QA gate). Read docs/REPO_MAP.md before scanning raw Dart/Swift files and run bash scripts/verify.sh instead of separate verbose check commands.
---
# Flutter Token Efficiency Workflow

## 1. Read the Symbol Map First
Before running broad directory scans or opening multiple source files to find providers, classes, routes, or iOS channel names:
1. Run `python3 scripts/gen_repo_map.py` if files were recently added.
2. View `docs/REPO_MAP.md` (~1–3 KB) to jump directly to exact file paths and symbol names.

## 2. Single-Command Compact QA Gates
Run `bash scripts/verify.sh` instead of invoking 4 separate commands with verbose test logs:
- Full pass: `bash scripts/verify.sh`
- Fast static + l10n check without tests: `bash scripts/verify.sh --quick`
- Single test file: `bash scripts/verify.sh --test test/m3/onboarding_and_paywall_test.dart`
- Re-generates `docs/REPO_MAP.md` automatically at the end of a passing run.

## 3. Subagent Tier Hygiene
When model-tier optimization is authorized:
- Use lighter/faster tiers for file exploration, log checks, ARB/JSON cultural translation & parity validation, and boilerplate checks.
- Keep the primary model for core architecture, personalization domain logic, complex Cupertino UI, and tricky debugging.
