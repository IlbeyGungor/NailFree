#!/usr/bin/env bash
set -euo pipefail

# Sync docs/BUILD_LOG.md to a Google Doc in Google Drive.
# Looks up existing doc by .antigravity/drive_doc.json OR Drive folder/title so
# new VMs update the same Google Doc in-place and new apps create their own.

DOC_PATH="${1:-docs/BUILD_LOG.md}"
META_FILE=".antigravity/drive_doc.json"
PROJECT_NAME="$(basename "$(pwd)")"
DOC_TITLE="${PROJECT_NAME} - Build Log"

if [ ! -f "${DOC_PATH}" ]; then
  echo "ERROR: ${DOC_PATH} not found." >&2
  exit 1
fi

mkdir -p .antigravity

extract_id() {
  python3 -c '
import json, re, sys
text = sys.stdin.read().strip()
try:
    data = json.loads(text)
    if isinstance(data, dict) and data.get("id"):
        print(data["id"])
        sys.exit(0)
except Exception:
    pass
m = re.search(r"\(ID:\s*([A-Za-z0-9_-]+)\)", text)
if m:
    print(m.group(1))
    sys.exit(0)
sys.exit(1)
'
}

if [ -f "${META_FILE}" ]; then
  EXISTING_TITLE="$(python3 -c "import json; print(json.load(open('${META_FILE}')).get('doc_title', ''))")"
  if [ "${EXISTING_TITLE}" = "${DOC_TITLE}" ]; then
    DOC_ID="$(python3 -c "import json; print(json.load(open('${META_FILE}'))['doc_id'])")"
    gdrive mutate update "${DOC_ID}" "${DOC_PATH}" --mime-type "application/vnd.google-apps.document"
    echo "Updated existing Google Doc (${DOC_TITLE}): ${DOC_ID}"
    exit 0
  fi
fi

FOLDER_ID="$(gdrive readonly search --name-exact "${PROJECT_NAME}" --json | python3 -c '
import json, sys
items = json.load(sys.stdin)
folders = [i for i in items if i.get("mimeType") == "application/vnd.google-apps.folder"]
print(folders[0]["id"] if folders else "")
')"

if [ -z "${FOLDER_ID}" ]; then
  FOLDER_ID="$(gdrive mutate mkdir "${PROJECT_NAME}" | extract_id)"
fi

DOC_ID="$(gdrive readonly search --parent-id "${FOLDER_ID}" --name-exact "${DOC_TITLE}" --json | python3 -c '
import json, sys
items = json.load(sys.stdin)
docs = [i for i in items if i.get("mimeType") == "application/vnd.google-apps.document"]
print(docs[0]["id"] if docs else "")
')"

if [ -n "${DOC_ID}" ]; then
  gdrive mutate update "${DOC_ID}" "${DOC_PATH}" --mime-type "application/vnd.google-apps.document"
  DOC_URL="$(gdrive readonly url "${DOC_ID}")"
else
  TMP_UPLOAD="/tmp/${PROJECT_NAME}_BUILD_LOG.md"
  cp "${DOC_PATH}" "${TMP_UPLOAD}"
  UPLOAD_OUT="$(gdrive mutate upload "${TMP_UPLOAD}" --parent "${FOLDER_ID}" --mime-type "application/vnd.google-apps.document")"
  rm -f "${TMP_UPLOAD}"
  DOC_ID="$(printf '%s' "${UPLOAD_OUT}" | extract_id)"
  gdrive mutate rename "${DOC_ID}" "${DOC_TITLE}" >/dev/null
  DOC_URL="$(gdrive readonly url "${DOC_ID}")"
fi

python3 - "${META_FILE}" "${FOLDER_ID}" "${DOC_ID}" "${DOC_TITLE}" "${DOC_URL}" <<'PY'
import json, sys
meta_file, folder_id, doc_id, doc_title, doc_url = sys.argv[1:]
with open(meta_file, "w", encoding="utf-8") as f:
    json.dump({
        "folder_id": folder_id,
        "doc_id": doc_id,
        "doc_title": doc_title,
        "doc_url": doc_url.strip(),
    }, f, indent=2)
    f.write("\n")
PY

echo "Synced Google Doc (${DOC_TITLE}): ${DOC_URL}"
