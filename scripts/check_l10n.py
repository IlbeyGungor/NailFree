#!/usr/bin/env python3
"""Validate ARB key parity, non-empty translations, ICU placeholders, and iOS InfoPlist.strings across en, de, es, fr, tr."""

import json
import re
import sys
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
L10N_DIR = ROOT_DIR / "lib" / "l10n"
IOS_RUNNER_DIR = ROOT_DIR / "ios" / "Runner"
TEMPLATE_LOCALE = "en"
REQUIRED_LOCALES = ["en", "de", "es", "fr", "tr"]
PLACEHOLDER_RE = re.compile(r"\{([a-zA-Z0-9_]+)(?:,|\})")


def load_arb(locale: str) -> dict:
    path = L10N_DIR / f"app_{locale}.arb"
    if not path.exists():
        raise FileNotFoundError(f"Missing ARB file: {path}")
    try:
        with path.open("r", encoding="utf-8") as f:
            return json.load(f)
    except json.JSONDecodeError as exc:
        raise ValueError(f"Invalid JSON in {path}: {exc}") from exc


def extract_keys(data: dict) -> dict[str, str]:
    return {k: v for k, v in data.items() if not k.startswith("@") and isinstance(v, str)}


def extract_placeholders(value: str) -> set[str]:
    return set(PLACEHOLDER_RE.findall(value))


def check_ios_infoplist_strings() -> bool:
    has_errors = False
    for locale in REQUIRED_LOCALES:
        path = IOS_RUNNER_DIR / f"{locale}.lproj" / "InfoPlist.strings"
        if not path.exists():
            print(f"[iOS {locale}] Missing {path}", file=sys.stderr)
            has_errors = True
            continue
        content = path.read_text(encoding="utf-8")
        if '"NSAlarmKitUsageDescription"' not in content:
            print(f"[iOS {locale}] Missing NSAlarmKitUsageDescription in {path}", file=sys.stderr)
            has_errors = True
    return has_errors


def main() -> int:
    try:
        template_data = load_arb(TEMPLATE_LOCALE)
    except (FileNotFoundError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    template_keys = extract_keys(template_data)
    has_errors = False

    # Check template empty values and @metadata placeholder declarations
    for key, tmpl_val in template_keys.items():
        if not tmpl_val.strip():
            print(f"[{TEMPLATE_LOCALE}] Empty value for key '{key}'", file=sys.stderr)
            has_errors = True
        tmpl_ph = extract_placeholders(tmpl_val)
        meta = template_data.get(f"@{key}", {})
        meta_ph = set((meta.get("placeholders") or {}).keys()) if isinstance(meta, dict) else set()
        if tmpl_ph != meta_ph:
            print(
                f"[{TEMPLATE_LOCALE}] @{key} placeholder metadata mismatch: text has {sorted(tmpl_ph)}, metadata has {sorted(meta_ph)}",
                file=sys.stderr,
            )
            has_errors = True

    for locale in REQUIRED_LOCALES:
        if locale == TEMPLATE_LOCALE:
            continue
        try:
            locale_data = load_arb(locale)
        except (FileNotFoundError, ValueError) as exc:
            print(f"ERROR: {exc}", file=sys.stderr)
            has_errors = True
            continue

        locale_keys = extract_keys(locale_data)

        missing = sorted(set(template_keys) - set(locale_keys))
        extra = sorted(set(locale_keys) - set(template_keys))

        if missing:
            print(f"[{locale}] Missing keys: {', '.join(missing)}", file=sys.stderr)
            has_errors = True
        if extra:
            print(f"[{locale}] Extra keys not in template: {', '.join(extra)}", file=sys.stderr)
            has_errors = True

        for key, tmpl_val in template_keys.items():
            if key not in locale_keys:
                continue
            loc_val = locale_keys[key]
            if not loc_val.strip():
                print(f"[{locale}] Empty translation for '{key}'", file=sys.stderr)
                has_errors = True
                continue
            tmpl_ph = extract_placeholders(tmpl_val)
            loc_ph = extract_placeholders(loc_val)
            if tmpl_ph != loc_ph:
                print(
                    f"[{locale}] Placeholder mismatch for '{key}': expected {sorted(tmpl_ph)}, got {sorted(loc_ph)}",
                    file=sys.stderr,
                )
                has_errors = True

    if check_ios_infoplist_strings():
        has_errors = True

    if has_errors:
        print("Localization check FAILED.", file=sys.stderr)
        return 1

    print(
        f"Localization check PASSED ({len(template_keys)} ARB keys + InfoPlist.strings across {', '.join(REQUIRED_LOCALES)})."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
