#!/usr/bin/env python3
"""Anti-AFK: nudge the mouse when the machine has been idle, so the screen
doesn't lock and presence stays "active". Only acts when there's been no real
input, so it never fights you while you're actually using the mouse/keyboard.

macOS only. Needs Accessibility permission (System Settings > Privacy &
Security > Accessibility) for the synthetic mouse events to register.

Tunable via env vars:
  ANTIAFK_IDLE      seconds of no input before nudging   (default 60)
  ANTIAFK_INTERVAL  seconds between idle checks          (default 5)
  ANTIAFK_PIXELS    jiggle distance in pixels            (default 1)
"""

import os
import sys
import time

import Quartz

IDLE_THRESHOLD = float(os.environ.get("ANTIAFK_IDLE", "60"))
CHECK_INTERVAL = float(os.environ.get("ANTIAFK_INTERVAL", "5"))
NUDGE_PIXELS = int(os.environ.get("ANTIAFK_PIXELS", "1"))


def idle_seconds():
    """Seconds since the last real HID input (mouse or keyboard)."""
    return Quartz.CGEventSourceSecondsSinceLastEventType(
        Quartz.kCGEventSourceStateHIDSystemState,
        Quartz.kCGAnyInputEventType,
    )


def mouse_location():
    point = Quartz.CGEventGetLocation(Quartz.CGEventCreate(None))
    return point.x, point.y


def move_mouse(x, y):
    event = Quartz.CGEventCreateMouseEvent(
        None, Quartz.kCGEventMouseMoved, (x, y), Quartz.kCGMouseButtonLeft
    )
    Quartz.CGEventPost(Quartz.kCGHIDEventTap, event)


def nudge():
    """Jiggle the cursor a hair back and forth and leave it exactly where it
    started. Posts real mouse-moved events, which resets the system idle timer
    and keeps the screen awake while keeping the pointer in the same spot."""
    x, y = mouse_location()
    for _ in range(2):
        move_mouse(x + NUDGE_PIXELS, y)
        time.sleep(0.05)
        move_mouse(x, y)
        time.sleep(0.05)


def main():
    print(
        f"anti-afk up: nudge after {IDLE_THRESHOLD:g}s idle, "
        f"checking every {CHECK_INTERVAL:g}s",
        flush=True,
    )
    while True:
        try:
            if idle_seconds() >= IDLE_THRESHOLD:
                nudge()
        except Exception as err:  # keep the loop alive; surface the cause
            print(f"anti-afk nudge failed: {err!r}", file=sys.stderr, flush=True)
        time.sleep(CHECK_INTERVAL)


if __name__ == "__main__":
    main()
