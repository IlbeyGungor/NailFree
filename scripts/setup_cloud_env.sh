#!/usr/bin/env bash
set -euo pipefail

# Strip any non-interactive early-return guard from ~/.bashrc
sed -i '/case \$- in/,/esac/d' ~/.bashrc 2>/dev/null || true

FLUTTER_DIR="/home/antigravity/flutter"
if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  echo "Installing latest stable Flutter SDK to ${FLUTTER_DIR}..."
  ARCHIVE_URL="$(python3 -c '
import json, urllib.request
data = json.loads(urllib.request.urlopen("https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json").read())
stable_hash = data["current_release"]["stable"]
rel = next(r for r in data["releases"] if r["hash"] == stable_hash)
print(data["base_url"] + "/" + rel["archive"])
')"
  curl -fsSL "${ARCHIVE_URL}" -o /tmp/flutter_sdk.tar.xz
  tar -xf /tmp/flutter_sdk.tar.xz -C /home/antigravity
  rm -f /tmp/flutter_sdk.tar.xz
fi

PATH_LINE='export PATH="/home/antigravity/flutter/bin:$PATH"'
grep -qxF "${PATH_LINE}" ~/.bashrc || echo "${PATH_LINE}" >> ~/.bashrc
export PATH="/home/antigravity/flutter/bin:$PATH"

flutter config --no-analytics --no-cli-animations
flutter pub get
flutter gen-l10n
dart run build_runner build
python3 scripts/check_l10n.py
if [ -f "scripts/gen_repo_map.py" ]; then
  python3 scripts/gen_repo_map.py
fi
