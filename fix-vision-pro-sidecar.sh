#!/usr/bin/env bash
#
# fix-vision-pro-sidecar
# ----------------------
# Fixes the macOS bug where mirroring / AirPlay / Sidecar refuses to connect
# with:  "End all other sharing, AirPlay, and mirroring instances..."
#
# The cause is a stale session left pinned in the mirroring agents (usually
# SidecarRelay from a previous iPad / Vision Pro / Apple TV connection). This
# script ends those sessions and lets launchd relaunch the agents clean, so
# the next connection attempt succeeds. Nothing is permanently disabled and no
# data is touched — launchd brings every agent back within a second or two.
#
# Usage:
#   ./fix-vision-pro-sidecar.sh
#
# No sudo required for the session-holding agents. A couple of system daemons
# (AirPlayXPCHelper, the root mediaremoted) are root-owned and only bounced if
# you run with sudo — they are rarely the cause, so this is optional.

set -uo pipefail

# User-owned agents that actually hold the stuck mirroring/sharing session.
AGENTS=(
  SidecarRelay        # iPad / Vision Pro / Sidecar display link
  AirPlayUIAgent      # AirPlay + screen-mirroring UI/session state
  replicatord         # screen mirroring (ReplicatorCore)
  mediaremoteagent    # media remote / AirPlay coordination
  sharingd            # AirDrop / Handoff / Continuity / sharing
  ControlCenter       # holds the Screen Mirroring menu state
)

bounce() {
  local name="$1"
  # Grab matching PIDs owned by the current user.
  local pids
  pids=$(pgrep -u "$USER" -x "$name" 2>/dev/null || true)
  if [[ -z "$pids" ]]; then
    printf '  •  %-18s not running\n' "$name"
    return
  fi
  # Try a graceful TERM first, then SIGKILL anything that ignores it
  # (an active session makes SidecarRelay ignore TERM).
  kill $pids 2>/dev/null || true
  sleep 1
  local still
  still=$(pgrep -u "$USER" -x "$name" 2>/dev/null || true)
  if [[ -n "$still" ]]; then
    kill -9 $still 2>/dev/null || true
    printf '  ✓  %-18s force-ended (pinned session cleared)\n' "$name"
  else
    printf '  ✓  %-18s ended\n' "$name"
  fi
}

echo "Ending stuck AirPlay / Sidecar / mirroring sessions…"
for a in "${AGENTS[@]}"; do
  bounce "$a"
done

echo
echo "Done. launchd relaunches these agents automatically (idle, no session)."
echo "Try mirroring / Sidecar / Vision Pro again now."
echo
echo "Still blocked? The 'other instance' is on the OTHER end:"
echo "  • The target (Apple TV / Vision Pro / TV / Mac) already has a device"
echo "    connected — disconnect it or restart the target."
echo "  • Another of your devices (iPhone/iPad on the same Apple ID) is"
echo "    already AirPlaying to that target — stop it there."
