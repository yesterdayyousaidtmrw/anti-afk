#!/usr/bin/env bash
# Anti-AFK uninstaller (macOS). Unloads and removes the LaunchAgent.
# Leaves the venv and source in place; delete the repo folder to fully remove.
set -euo pipefail

LABEL="com.antiafk"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

launchctl unload "$PLIST" 2>/dev/null || true
rm -f "$PLIST"
echo "Unloaded and removed $PLIST"
echo "(venv kept — delete this folder to remove everything.)"
