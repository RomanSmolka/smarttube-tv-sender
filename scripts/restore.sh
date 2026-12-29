#!/usr/bin/env bash
# Restores a version from backups/ into the working file (backs it up before overwriting).
#
#   ./scripts/restore.sh            # lists the available backups
#   ./scripts/restore.sh 1.0.1      # restores version 1.0.1
set -euo pipefail

cd "$(dirname "$0")/.."

if [ $# -eq 0 ]; then
  echo "Mevcut yedekler:"
  ls -1 backups/smarttube-sender-v*.user.js 2>/dev/null | sed 's|backups/smarttube-sender-v||; s|\.user\.js||; s|^|  |' || true
  echo
  echo "Kullanım: ./scripts/restore.sh <sürüm>"
  exit 0
fi

VERSION="$1"
BACKUP="backups/smarttube-sender-v${VERSION}.user.js"

if [ ! -f "$BACKUP" ]; then
  echo "HATA: $BACKUP bulunamadı." >&2
  exit 1
fi

# Back up the current state too before restoring
./scripts/backup.sh >/dev/null

cp -p "$BACKUP" smarttube-sender.user.js
echo "geri yüklendi: $BACKUP -> smarttube-sender.user.js"
echo "hatırlatma: Tampermonkey panelinde script içeriğini yeni hâliyle değiştir."
