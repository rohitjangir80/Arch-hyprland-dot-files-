#!/usr/bin/env bash
# Keep simultaneous idle and sleep requests from racing.
exec 9>"${XDG_RUNTIME_DIR:?}/hypridle-lock.guard"
flock -n 9 || exit 0

locked() {
    timeout 0.3s hyprctl -j locked | jq -e '.locked == true' >/dev/null
}

locked && exit 0
# IPC can exit successfully even if the target is missing.
timeout 1s qs -c jangir-Shell ipc call lock activate
for attempt in {1..10}; do
    locked && exit 0
    sleep 0.08
done
exec hyprlock
