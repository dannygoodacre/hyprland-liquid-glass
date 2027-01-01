#!/bin/sh
# Lock the session with the Quickshell lock screen (Lock.qml), falling back
# to hyprlock if it fails to start or logs errors while coming up, so a
# broken lock screen can never leave the session unlocked or unusable.
QS_LOCK="$HOME/.config/liquid-glass-session/quickshell/Lock.qml"
LOG="${XDG_RUNTIME_DIR:-/tmp}/qs-lock.log"

# Already locked by us or by hyprlock.
pgrep -f "^(/usr/bin/)?qs .*Lock\.qml" >/dev/null && exit 0
pidof hyprlock >/dev/null && exit 0

# Snapshot each screen for the lock animation (lock/Arrive.qml). It stays in
# the private, in-memory runtime directory and is removed once loaded.
snapshots() { rm -f "${XDG_RUNTIME_DIR:?}"/lock-snap-*.ppm; }
if [ -n "$XDG_RUNTIME_DIR" ]; then
    snapshots
    for o in $(hyprctl monitors -j | jq -r '.[].name'); do
        timeout 1 grim -t ppm -o "$o" "$XDG_RUNTIME_DIR/lock-snap-$o.ppm"
    done
    trap snapshots EXIT
fi

qs --no-duplicate -p "$QS_LOCK" >"$LOG" 2>&1 &
pid=$!

fallback() {
    kill "$pid" 2>/dev/null
    [ -n "$XDG_RUNTIME_DIR" ] && snapshots
    exec hyprlock
}

# Wait for the config to load (up to 5 s).
i=0
while [ $i -lt 50 ]; do
    grep -q "Configuration Loaded" "$LOG" && break
    grep -q -i "Failed to load configuration" "$LOG" && fallback
    kill -0 "$pid" 2>/dev/null || fallback
    sleep 0.1
    i=$((i + 1))
done
[ $i -ge 50 ] && fallback

# Then give the lock surfaces a moment, and bail out on any QML error.
sleep 1.2
grep -q -E "ERROR|TypeError|ReferenceError|is not a type|unavailable" "$LOG" && fallback
kill -0 "$pid" 2>/dev/null || fallback
exit 0
