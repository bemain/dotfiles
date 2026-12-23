#!/bin/sh
CHEZMOI_SOURCE="$HOME/.local/share/chezmoi"
MARKER="$HOME/.openrig/agents-container-autostart"

# After a clean stop the daemon treats the kernel as deliberately stopped and does not restore
# it, and draft-aware seats refuse lifecycle work; both are handled here.
seat_names() {
  rig ps --nodes -A --json | python3 -c 'import json,sys; [print(r["canonicalSessionName"]) for r in json.load(sys.stdin)]'
}
draft_aware_seats() {
  for seat in $(seat_names); do
    mode=$(rig seat status "$seat" --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["typingGuard"]["desiredMode"])')
    [ "$mode" = draft-aware ] && echo "$seat"
  done
  return 0
}
kernel_recoverable() {
  rig ps --nodes --rig kernel --json \
    | python3 -c 'import json,sys; sys.exit(0 if any(r["lifecycleState"] in ("recoverable","detached") for r in json.load(sys.stdin)) else 1)'
}
restore_seats() {
  rig daemon start
  guarded=$(draft_aware_seats)
  for seat in $guarded; do rig seat set-typing-guard "$seat" --mode off --reason "container start: restore"; done
  if kernel_recoverable; then rig up kernel --existing; fi
  rig start --last --json
  for seat in $guarded; do rig seat set-typing-guard "$seat" --mode draft-aware --reason "container start: restore done"; done
}

# Claude, OpenRig and herdr configuration is benjamin's, applied from his read-only chezmoi folder
# on every start. chezmoi touches only the files it manages, so agent state next to them stays.
if [ -d "$CHEZMOI_SOURCE" ]; then
  chezmoi apply --source "$CHEZMOI_SOURCE" --exclude scripts --force "$HOME/.claude" "$HOME/.openrig" "$HOME/.config/herdr" \
    || echo "agents-entrypoint: chezmoi apply failed" >&2
fi

mkdir -p -m 0700 "$XDG_RUNTIME_DIR"
env -u WAYLAND_DISPLAY WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 \
  sway --config /etc/sway/headless.conf >/tmp/sway.log 2>&1 &
# Seats use the fixed name in WAYLAND_DISPLAY; sway picks its own socket name.
for _ in 1 2 3 4 5 6 7 8 9 10; do
  SOCKET=$(ls "$XDG_RUNTIME_DIR" 2>/dev/null | grep -E '^wayland-[0-9]+$' | head -1)
  [ -n "$SOCKET" ] && ln -sf "$SOCKET" "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" && break
  sleep 1
done

# The daemon starts only once the marker exists, so the container can run before the rigs
# move in without competing with the daemon in `fedora`.
if [ -f "$MARKER" ]; then
  # A fresh container start means no earlier daemon survived, so any record is stale; it would
  # make `rig start` refuse to start. Archived, not deleted, for diagnosis.
  if [ -f "$HOME/.openrig/daemon.json" ]; then
    mv "$HOME/.openrig/daemon.json" "$HOME/.openrig/daemon.json.stale-$(date -u +%Y%m%dT%H%M%SZ)"
  fi
  restore_seats > /tmp/rig-start.log 2>&1 || echo "agents-entrypoint: seat restore failed" >&2
  # Herdr runs in a background tmux session so `agents` on the host can attach to a ready view.
  tmux new-session -d -s herdr-host -x 200 -y 50 herdr
  sleep 3
  # Herdr restores its workspaces; tiles with a resume command reattach once their seats exist.
  # Open the kernel view only when herdr has none, so a start never adds a duplicate space.
  if ! herdr workspace list | python3 -c 'import json,sys; sys.exit(0 if any(w["label"].startswith("openrig kernel") for w in json.load(sys.stdin)["result"]["workspaces"]) else 1)'; then
    rig terminal open saved:kernel --provider herdr --json > /tmp/herdr-view.json 2>&1 \
      || echo "agents-entrypoint: herdr view failed" >&2
  fi
fi

# The shell stays in the foreground so podman's SIGTERM reaches it and the daemon records a clean
# shutdown; `exec sleep` would take the signal instead and the daemon would die unrecorded.
stop_daemon() {
  if [ -f "$MARKER" ]; then
    rig daemon stop || echo "agents-entrypoint: rig daemon stop failed" >&2
  fi
  exit 0
}
trap stop_daemon TERM INT
sleep infinity &
wait $!
