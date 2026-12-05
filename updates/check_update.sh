
#!/system/bin/sh

REPO="https://raw.githubusercontent.com/aminejaguar58-dot/AEGIS-Play-Integrity/main"
REMOTE="$REPO/updates/version.json"

MODULE_PROP="/data/adb/modules/aegis_play_integrity/module.prop"
DIR="/data/adb/aegis"
LOG="$DIR/update.log"
TMP="$DIR/version.json.tmp"

mkdir -p "$DIR"

log() {
    echo "[$(date)] $1" >> "$LOG"
}

if command -v curl >/dev/null 2>&1; then
    curl -fsSL --max-time 20 "$REMOTE" -o "$TMP"
elif command -v wget >/dev/null 2>&1; then
    wget -q -T 20 "$REMOTE" -O "$TMP"
else
    log "ERROR: No downloader available"
    exit 1
fi

if [ $? -ne 0 ] || [ ! -s "$TMP" ]; then
    rm -f "$TMP"
    log "ERROR: Download failed"
    exit 1
fi

REMOTE_VERSION=$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$TMP" | head -n 1)
LOCAL_VERSION=$(sed -n 's/^version=//p' "$MODULE_PROP" | head -n 1)

case "$REMOTE_VERSION:$LOCAL_VERSION" in
    *[!0-9.:]*|:*|*:) 
        rm -f "$TMP"
        log "ERROR: Invalid version"
        exit 1
        ;;
esac

if ! grep -Eq '^[0-9]+([.][0-9]+){1,3}$' "$REMOTE_VERSION" ||
   ! grep -Eq '^[0-9]+([.][0-9]+){1,3}$' "$LOCAL_VERSION"; then
    rm -f "$TMP"
    log "ERROR: Invalid version format"
    exit 1
fi

version_gt() {
    awk -v a="$1" -v b="$2" 'BEGIN {
        split(a,x,".")
        split(b,y,".")
        for(i=1;i<=4;i++) {
            if ((x[i]+0) > (y[i]+0)) exit 0
            if ((x[i]+0) < (y[i]+0)) exit 1
        }
        exit 1
    }'
}

mv "$TMP" "$DIR/remote-version.json"

log "Installed version: $LOCAL_VERSION"
log "Online version: $REMOTE_VERSION"

if version_gt "$REMOTE_VERSION" "$LOCAL_VERSION"; then
    log "UPDATE AVAILABLE: $REMOTE_VERSION"
else
    log "AEGIS is up to date"
fi

exit 0
