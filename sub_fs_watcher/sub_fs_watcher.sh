#!/usr/bin/env bash
set -euo pipefail

# --- CONFIG ---
SRC_DIR=""
DEST_DIR=""

# Mirror options:
# Use --exclude to not keep track of certain paths (files or directories)
RSYNC_OPTS=(-a --delete)

# inotify events to react to:
EVENTS="modify,create,delete,move,attrib"

# Debounce seconds (helps during bursts of writes):
# For Windows-WSL set this to 1-2, since there is latency between communication between these two filesystems
DEBOUNCE="2"
# --------------

sync_now() {
  rsync "${RSYNC_OPTS[@]}" -- "$SRC_DIR"/ "$DEST_DIR"/
}

echo "Starting sub_fs_watcher"
echo "SRC:  $SRC_DIR"
echo "DEST: $DEST_DIR"

# Initial sync
sync_now

# Watch recursively and continuously
inotifywait -m -r -e "$EVENTS" --format '%w%f' "$SRC_DIR" | while read -r _changed; do
  sleep "$DEBOUNCE"
  sync_now
done
