#!/usr/bin/env python3
"""Validate ARB key parity and ICU placeholder consistency across en, de, es, fr, tr."""

import json
import re
import sys
from pathlib import Path

L10N_DIR = Path(__file__).resolve().parent.parent / "lib" / "l10n"
TEMPLATE_LOCALE = "en"
REQUIRED_LOCALES = ["en", "de", "es", "fr", "tr"]
PLACEHOLDER_RE = re.compile(r"\{([a-zA-Z0-9_]+)(?:,|\})")


def load_arb(locale: str) -> dict:
    path = L10N_DIR / f"app_{locale}.arb"
    if not path.exists():
        raise FileNotFoundError(f"Missing ARB file: {path}")
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def extract_keys(data: dict) -> dict[str, str]:
    return {k: v for k, v in data.items() if not k.startswith("@") and isinstance(v, str)}


def extract_placeholders(value: str) -> set[str]:
    return set(PLACEHOLDER_RE.findall(value))


def main() -> int:
    try:
        template_data = load_arb(TEMPLATE_LOCALE)
    except FileNotFoundError as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 1

    template_keys = extract_keys(template_data)
    has_errors = False

    for locale in REQUIRED_LOCALES:
        if locale == TEMPLATE_LOCALE:
            continue
        try:
            locale_data = load_arb(locale)
        except FileNotFoundError as exc:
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
            tmpl_ph = extract_placeholders(tmpl_val)
            loc_ph = extract_placeholders(locale_keys[key])
            if tmpl_ph != loc_ph:
                print(
                    f"[{locale}] Placeholder mismatch for '{key}': expected {sorted(tmpl_ph)}, got {sorted(loc_ph)}",
                    file=sys.stderr,
                )
                has_errors = True

    if has_errors:
        print("Localization check FAILED.", file=sys.stderr)
        return 1

    print(f"Localization check PASSED ({len(template_keys)} keys across {', '.join(REQUIRED_LOCALES)}).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
