#!/system/bin/sh

REPO="https://raw.githubusercontent.com/aminejaguar58-dot/AEGIS-Play-Integrity/main"
REMOTE="$REPO/updates/version.json"

LOCAL="/data/adb/aegis/version.json"
LOG="/data/adb/aegis/update.log"

mkdir -p /data/adb/aegis

echo "Checking AEGIS updates..." >> "$LOG"

if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$REMOTE" -o "$LOCAL.tmp"
elif command -v wget >/dev/null 2>&1; then
    wget -q "$REMOTE" -O "$LOCAL.tmp"
else
    echo "ERROR: No downloader available" >> "$LOG"
    exit 1
fi

if [ $? -ne 0 ] || [ ! -s "$LOCAL.tmp" ]; then
    echo "Update check failed" >> "$LOG"
    rm -f "$LOCAL.tmp"
    exit 1
fi

if ! grep -q '"version"' "$LOCAL.tmp"; then
    echo "Invalid version file" >> "$LOG"
    rm -f "$LOCAL.tmp"
    exit 1
fi

mv "$LOCAL.tmp" "$LOCAL"
echo "Online version information received" >> "$LOG"
