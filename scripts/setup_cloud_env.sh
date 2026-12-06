#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
toolchain_root="${NAILFREE_TOOLCHAIN_ROOT:-$(dirname "$project_root")/flutter-toolchain}"
export PUB_CACHE="${PUB_CACHE:-$toolchain_root/pub}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$toolchain_root/config}"
export FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true
mkdir -p "$PUB_CACHE" "$XDG_CONFIG_HOME"

if ! command -v flutter >/dev/null 2>&1; then
  if [[ ! -x "$toolchain_root/flutter/bin/flutter" ]]; then
    git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$toolchain_root/flutter"
  fi
  export PATH="$toolchain_root/flutter/bin:$PATH"
fi

cd "$project_root"
flutter pub get
flutter gen-l10n
env -u HOME dart run build_runner build
env -u HOME bash scripts/verify.sh
