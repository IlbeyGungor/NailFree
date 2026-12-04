#!/usr/bin/env python3
"""Generate a compact zero-LLM-token symbol & architecture map at docs/REPO_MAP.md."""

from __future__ import annotations

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT_FILE = ROOT / "docs" / "REPO_MAP.md"

DART_TYPE_RE = re.compile(
    r"^(?:abstract\s+(?:final\s+|interface\s+)?|sealed\s+|base\s+|final\s+)?"
    r"(?:class|enum|mixin|extension)\s+([A-Za-z0-9_]+)",
    re.MULTILINE,
)
DART_PROVIDER_RE = re.compile(
    r"^final\s+([A-Za-z0-9_]+Provider)\s*=", re.MULTILINE
)
DART_FUNC_RE = re.compile(
    r"^(?:Future<[^>]+>|Stream<[^>]+>|Widget|void|bool|String|int|double)\s+"
    r"([a-zA-Z0-9_]+)\s*\(",
    re.MULTILINE,
)
SWIFT_TYPE_RE = re.compile(
    r"^\s*(?:final\s+|@objc\s+)*(?:class|struct|enum|protocol)\s+([A-Za-z0-9_]+)",
    re.MULTILINE,
)
SWIFT_CHANNEL_RE = re.compile(r'"(com\.[a-zA-Z0-9_./-]+)"')


def collect_dart_symbols(path: Path) -> list[str]:
    text = path.read_text(encoding="utf-8", errors="replace")
    types = DART_TYPE_RE.findall(text)
    providers = DART_PROVIDER_RE.findall(text)
    funcs = [f for f in DART_FUNC_RE.findall(text) if not f.startswith("_")]
    parts: list[str] = []
    if types:
        parts.append("types: " + ", ".join(types[:6]) + (" …" if len(types) > 6 else ""))
    if providers:
        parts.append("providers: " + ", ".join(providers[:6]) + (" …" if len(providers) > 6 else ""))
    if funcs and not types:
        parts.append("fns: " + ", ".join(funcs[:5]))
    return parts


def collect_swift_symbols(path: Path) -> list[str]:
    text = path.read_text(encoding="utf-8", errors="replace")
    types = SWIFT_TYPE_RE.findall(text)
    channels = sorted(set(SWIFT_CHANNEL_RE.findall(text)))
    parts: list[str] = []
    if types:
        parts.append("types: " + ", ".join(types))
    if channels:
        parts.append("channels: " + ", ".join(channels))
    return parts


def count_l10n() -> str:
    en_arb = ROOT / "lib" / "l10n" / "app_en.arb"
    arb_keys = 0
    if en_arb.exists():
        data = json.loads(en_arb.read_text(encoding="utf-8"))
        arb_keys = sum(1 for k in data if not k.startswith("@"))
    content_dir = ROOT / "assets" / "content" / "en"
    content_files = sorted(p.name for p in content_dir.glob("*.json")) if content_dir.exists() else []
    return f"{arb_keys} ARB keys (`en/de/es/fr/tr`), {len(content_files)} content packs (`{', '.join(content_files)}`)"


def main() -> int:
    lines: list[str] = [
        "# Compact Code & Symbol Map",
        "",
        "> Auto-generated via `python3 scripts/gen_repo_map.py` (0 LLM tokens). Read this before scanning raw files.",
        "",
        f"- **L10n & Content:** {count_l10n()}",
        "",
        "## `lib/` Modules",
    ]

    lib_dir = ROOT / "lib"
    dart_files = sorted(
        p for p in lib_dir.rglob("*.dart")
        if not p.name.endswith(".g.dart") and not p.name.startswith("app_localizations")
    ) if lib_dir.exists() else []
    for f in dart_files:
        rel = f.relative_to(ROOT).as_posix()
        symbols = collect_dart_symbols(f)
        suffix = f" — {'; '.join(symbols)}" if symbols else ""
        lines.append(f"- `{rel}`{suffix}")

    lines.extend(["", "## `ios/Runner/` Bridges & Config"])
    runner_dir = ROOT / "ios" / "Runner"
    swift_files = sorted(runner_dir.glob("*.swift")) if runner_dir.exists() else []
    for f in swift_files:
        rel = f.relative_to(ROOT).as_posix()
        symbols = collect_swift_symbols(f)
        suffix = f" — {'; '.join(symbols)}" if symbols else ""
        lines.append(f"- `{rel}`{suffix}")

    lines.extend(["", "## `test/` Suites"])
    test_dir = ROOT / "test"
    if test_dir.exists():
        for f in sorted(test_dir.rglob("*.dart")):
            lines.append(f"- `{f.relative_to(ROOT).as_posix()}`")

    OUT_FILE.parent.mkdir(parents=True, exist_ok=True)
    OUT_FILE.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Generated {OUT_FILE.relative_to(ROOT)} ({len(dart_files)} Dart files, {len(swift_files)} Swift files).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
