# fix-vision-pro-sidecar

One-line fix for the macOS bug where **Screen Mirroring, AirPlay, or Sidecar won't connect** and you get:

> **"End all other sharing, AirPlay, and mirroring instances before you can start a new one."**

…even though nothing is obviously mirroring.

## Why it happens

A previous connection (iPad Sidecar, Apple Vision Pro Mac display, Apple TV, or another Mac) leaves a **stale session pinned** inside macOS's mirroring agents — most often `SidecarRelay`. macOS thinks a session is still active and refuses to start a new one. Quitting apps doesn't clear it because these are background system agents.

## The fix

This script ends the session-holding agents (`SidecarRelay`, `AirPlayUIAgent`, `replicatord`, `mediaremoteagent`, `sharingd`, `ControlCenter`). `launchd` immediately relaunches them **clean, with no active session**, so your next connection works.

- ✅ No `sudo` needed
- ✅ Nothing is permanently disabled — agents come back in ~1 second
- ✅ No files, settings, or data touched
- ✅ Safe to run any time it gets stuck

## Usage

```bash
curl -fsSL https://raw.githubusercontent.com/time-attack/fix-vision-pro-sidecar/main/fix-vision-pro-sidecar.sh | bash
```

Or clone and run:

```bash
git clone https://github.com/time-attack/fix-vision-pro-sidecar.git
cd fix-vision-pro-sidecar
chmod +x fix-vision-pro-sidecar.sh
./fix-vision-pro-sidecar.sh
```

Then try mirroring / Sidecar / Vision Pro again.

## Still blocked?

If it still complains after running this, the "other instance" is on the **other end**, not your Mac:

- The **target** (Apple TV / Vision Pro / TV / Mac) already has a device connected — disconnect it or restart the target.
- **Another of your devices** (iPhone/iPad on the same Apple ID) is already AirPlaying to that target — stop it there.

## What it does *not* do

It does **not** disable AirDrop, Handoff, Continuity, or AirPlay Receiver. It only ends the *current stuck session* and lets the agents restart. To permanently turn features off, use **System Settings → General → AirDrop & Handoff**.

## License

MIT
