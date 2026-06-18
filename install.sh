#!/usr/bin/env bash
# Anti-AFK installer (macOS). Creates a Python venv, installs the one
# dependency (pyobjc Quartz), and registers a LaunchAgent so the mouse-nudger
# starts at login and stays running. Safe to re-run.
set -euo pipefail

LABEL="com.antiafk"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV="$SCRIPT_DIR/.venv"
PY_SRC="$SCRIPT_DIR/anti_afk.py"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

[ "$(uname)" = "Darwin" ] || { echo "anti-afk is macOS only." >&2; exit 1; }
command -v python3 >/dev/null || { echo "python3 not found on PATH." >&2; exit 1; }

echo "==> Creating venv at $VENV"
python3 -m venv "$VENV"
"$VENV/bin/pip" install --quiet --upgrade pip pyobjc-framework-Quartz
"$VENV/bin/python3" -c "import Quartz" || { echo "Quartz import failed." >&2; exit 1; }

echo "==> Writing LaunchAgent $PLIST"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<PLISTEOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>
    <key>ProgramArguments</key>
    <array>
        <string>$VENV/bin/python3</string>
        <string>$PY_SRC</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
    <key>ProcessType</key>
    <string>Background</string>
    <key>StandardOutPath</key>
    <string>/tmp/antiafk.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/antiafk.err</string>
</dict>
</plist>
PLISTEOF

echo "==> Loading LaunchAgent"
launchctl unload "$PLIST" 2>/dev/null || true
launchctl load -w "$PLIST"

cat <<DONE

Installed. Running now and starts at every login.

IMPORTANT — grant Accessibility or the nudges are silently ignored:
  System Settings > Privacy & Security > Accessibility
  add / enable:  $VENV/bin/python3

Logs:      /tmp/antiafk.log  and  /tmp/antiafk.err
Uninstall: $SCRIPT_DIR/uninstall.sh
DONE
