#!/usr/bin/env bash
# Generates the Chrome/Chromium extension from the userscript source.
#
#   ./scripts/build-extension.sh
#
# Then: chrome://extensions → Developer mode → "Load unpacked"
# → select the smarttube-tv-sender/extension folder. After an update, press the
# extension's "Reload" button.
set -euo pipefail

cd "$(dirname "$0")/.."

SOURCE="smarttube-sender.user.js"
VERSION="$(sed -n 's|^// @version *||p' "$SOURCE" | head -1 | tr -d '[:space:]')"

if [ -z "$VERSION" ]; then
  echo "HATA: $SOURCE içinde @version bulunamadı." >&2
  exit 1
fi

mkdir -p extension/icons
node scripts/make-icons.cjs >/dev/null

{
  echo "// AUTO-GENERATED — do not edit by hand."
  echo "// Source: smarttube-sender.user.js (v${VERSION}) — to update: ./scripts/build-extension.sh"
  sed '1,/^\/\/ ==\/UserScript==$/d' "$SOURCE"
} > extension/content.js

sed -i '' "s/\"version\": \"[^\"]*\"/\"version\": \"${VERSION}\"/" extension/manifest.json

echo "hazır: extension/ (v${VERSION})"
echo "  content.js : $(wc -l < extension/content.js | tr -d ' ') satır"
echo "  manifest   : $(grep -o '"version": "[^"]*"' extension/manifest.json)"
