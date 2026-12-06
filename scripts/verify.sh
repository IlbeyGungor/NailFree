#!/usr/bin/env bash
set -euo pipefail

# Compact single-command quality gate runner.
# Prints short summary lines on success and full failure tail only when a gate fails.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}"

TOOLCHAIN_ROOT="${NAILFREE_TOOLCHAIN_ROOT:-$(dirname "${ROOT_DIR}")/flutter-toolchain}"
PORTABLE_SDK="${TOOLCHAIN_ROOT}/flutter/bin"
USE_PORTABLE_SDK=0
if [[ -x "${PORTABLE_SDK}/flutter" ]]; then
  export PATH="${PORTABLE_SDK}:$PATH"
  export PUB_CACHE="${PUB_CACHE:-${TOOLCHAIN_ROOT}/pub}"
  export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-${TOOLCHAIN_ROOT}/config}"
  export FLUTTER_SUPPRESS_ANALYTICS=true
  USE_PORTABLE_SDK=1
fi

run_flutter_tool() {
  if [[ "${USE_PORTABLE_SDK}" -eq 1 ]]; then
    env -u HOME "$@"
  else
    "$@"
  fi
}

VERBOSE=0
RUN_L10N=1
RUN_FORMAT=1
RUN_ANALYZE=1
RUN_TEST=1
TEST_TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --verbose|-v)
      VERBOSE=1
      shift
      ;;
    --quick)
      RUN_TEST=0
      shift
      ;;
    --no-format)
      RUN_FORMAT=0
      shift
      ;;
    --test)
      TEST_TARGET="${2:-}"
      shift 2
      ;;
    *)
      echo "Unknown flag: $1" >&2
      exit 2
      ;;
  esac
done

run_gate() {
  local label="$1"
  shift
  local log_file
  log_file="$(mktemp)"
  if "$@" >"${log_file}" 2>&1; then
    if [[ "${VERBOSE}" -eq 1 ]]; then
      echo "[PASS] ${label}"
      cat "${log_file}"
    else
      local summary
      summary="$(grep -E 'Localization check PASSED|Formatted [0-9]+ files|No issues found|All tests passed' "${log_file}" | tail -n 1 || true)"
      if [[ -n "${summary}" ]]; then
        echo "[PASS] ${label}: ${summary}"
      else
        echo "[PASS] ${label}"
      fi
    fi
    rm -f "${log_file}"
  else
    local rc=$?
    echo "[FAIL] ${label} (exit ${rc})" >&2
    tail -n 60 "${log_file}" >&2
    rm -f "${log_file}"
    return "${rc}"
  fi
}

if [[ "${RUN_L10N}" -eq 1 && -f "scripts/check_l10n.py" ]]; then
  run_gate "l10n" python3 scripts/check_l10n.py
fi

if [[ "${RUN_FORMAT}" -eq 1 ]]; then
  run_gate "format" run_flutter_tool dart format --output=none --set-exit-if-changed lib test
fi

if [[ "${RUN_ANALYZE}" -eq 1 ]]; then
  run_gate "analyze" run_flutter_tool flutter analyze --fatal-infos
fi

if [[ "${RUN_TEST}" -eq 1 ]]; then
  if [[ -n "${TEST_TARGET}" ]]; then
    run_gate "test(${TEST_TARGET})" run_flutter_tool flutter test "${TEST_TARGET}"
  else
    run_gate "test" run_flutter_tool flutter test
  fi
fi

if [[ -f "scripts/gen_repo_map.py" ]]; then
  python3 scripts/gen_repo_map.py >/dev/null
  echo "[PASS] repo_map: updated docs/REPO_MAP.md"
fi
