# anti-afk

Tiny macOS daemon that nudges the mouse a single pixel **only when you're idle**, so the screen never locks and your presence stays "active". When you're actually using the machine it does nothing — it watches the system idle timer and only acts after there's been no real input.

Unlike `caffeinate`, this posts a real input event, so it also resets the "away" timers in chat apps (Slack/Teams green dot), not just display sleep.

## Install

```sh
git clone https://github.com/yesterdayyousaidtmrw/anti-afk.git
cd anti-afk
./install.sh
```

This creates a self-contained venv, installs the one dependency (`pyobjc-framework-Quartz`), and registers a LaunchAgent that runs now and at every login.

### Grant Accessibility (required)

Synthetic mouse events need Accessibility permission or they're silently ignored:

**System Settings → Privacy & Security → Accessibility** → enable the venv python the installer prints (`.venv/bin/python3`).

## Configure

Defaults: nudge after **60s** idle, check every **5s**, jiggle **1px**. Override with env vars — add an `EnvironmentVariables` block to `~/Library/LaunchAgents/com.antiafk.plist`, then re-run `./install.sh`:

```xml
<key>EnvironmentVariables</key>
<dict>
    <key>ANTIAFK_IDLE</key><string>120</string>
    <key>ANTIAFK_INTERVAL</key><string>10</string>
    <key>ANTIAFK_PIXELS</key><string>2</string>
</dict>
```

Keep `ANTIAFK_IDLE` below your screen-lock delay so it acts before the lock.

## Uninstall

```sh
./uninstall.sh
```

Unloads and removes the LaunchAgent. Delete the folder to remove the venv too.

## Logs

`/tmp/antiafk.log` (stdout) and `/tmp/antiafk.err` (stderr).
