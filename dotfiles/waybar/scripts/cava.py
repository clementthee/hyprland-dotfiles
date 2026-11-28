#!/usr/bin/env python3
"""cava.py — Waybar audio visualizer, event-driven.

Cava only runs while some sink-input is actually playing (not corked).
State changes come from `pactl subscribe`; no polling, no fork loops.
Idle cost: one blocked read() on pactl subscribe.
"""
import json
import os
import selectors
import subprocess
import sys

BARS = 8
FRAMERATE = 20
MAX_LEVEL = 7
GLYPHS = " ▂▃▄▅▆▇█"
BLANK = " " * BARS
CONFIG = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "cava_waybar.conf")

CAVA_CONF = f"""[general]
bars = {BARS}
framerate = {FRAMERATE}
autosens = 1
[input]
method = pulse
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = {MAX_LEVEL}
"""


def audio_playing():
    """True if any sink-input exists and is not corked."""
    try:
        out = subprocess.run(
            ["pactl", "-f", "json", "list", "sink-inputs"],
            capture_output=True, timeout=3, check=True,
        ).stdout
        return any(not s.get("corked", False) for s in json.loads(out))
    except (subprocess.SubprocessError, OSError, ValueError):
        return False


def emit(text):
    print(text, flush=True)


def render(line):
    levels = [int(c) for c in line.split(";") if c.isdigit()]
    if not levels:
        return BLANK
    return "".join(GLYPHS[min(MAX_LEVEL, v)] for v in levels[:BARS])


def stop(proc):
    if proc and proc.poll() is None:
        proc.terminate()
        try:
            proc.wait(timeout=1)
        except subprocess.TimeoutExpired:
            proc.kill()


def main():
    with open(CONFIG, "w") as f:
        f.write(CAVA_CONF)

    sel = selectors.DefaultSelector()
    sub = subprocess.Popen(
        ["pactl", "subscribe"], stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL, text=True, bufsize=1,
    )
    sel.register(sub.stdout, selectors.EVENT_READ, "pactl")
    cava = None
    emit(BLANK)
    dirty = True  # evaluate once at startup

    try:
        while True:
            if dirty:
                dirty = False
                want = audio_playing()
                if want and cava is None:
                    cava = subprocess.Popen(
                        ["cava", "-p", CONFIG], stdout=subprocess.PIPE,
                        stderr=subprocess.DEVNULL, text=True, bufsize=1,
                    )
                    sel.register(cava.stdout, selectors.EVENT_READ, "cava")
                elif not want and cava is not None:
                    sel.unregister(cava.stdout)
                    stop(cava)
                    cava = None
                    emit(BLANK)

            for key, _ in sel.select():
                line = key.fileobj.readline()
                if key.data == "pactl":
                    if not line:
                        return 1  # pulse/pipewire went away; waybar restarts us
                    if "sink-input" in line or "server" in line:
                        dirty = True
                elif line:
                    emit(render(line.strip()))
                else:  # cava died on its own
                    sel.unregister(key.fileobj)
                    cava = None
                    dirty = True
    finally:
        stop(cava)
        stop(sub)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        pass
