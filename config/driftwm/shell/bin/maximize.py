#!/usr/bin/env python3
"""Maximize the focused window *with* the gaps: same size as every other app
(6px from the screen edges, below the dock), and centre the view on it.
Run again to put it back the way it was.

driftwm's own fit-window fills the whole usable area edge to edge, which is
why this exists."""
import json
import os
import subprocess
import sys

GAP, DOCK = 6, 38          # outer gap and dock height, same as the config
DOCK_SHIFT = DOCK // 2     # usable-area centre sits this far below the screen centre
STORE = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "driftwm-max.json")


def msg(*args):
    out = subprocess.run(["driftwm", "msg", "--json", *map(str, args)],
                         capture_output=True, text=True).stdout
    return json.loads(out) if out.strip() else {}


def main():
    st = msg("state").get("Ok", {}).get("State", {})
    out = next((o for o in st.get("outputs", []) if o.get("active")), None)
    sw, sh = out["size"] if out else (1920, 1080)
    W, H = sw - 2 * GAP, sh - DOCK - 2 * GAP     # 1920x1080 gives 1908x1030
    win = next((w for w in st.get("windows", []) if w.get("is_focused")), None)
    if not win or win.get("is_widget"):
        return 0
    wid = win["id"]
    try:
        saved = json.load(open(STORE))
    except (OSError, ValueError):
        saved = {}

    key = str(wid)
    if list(win["size"]) == [W, H] and key in saved:
        # restore
        prev = saved.pop(key)
        msg("resize", "--id", wid, *prev["size"])
        msg("move", "--id", wid, *prev["position"])
    else:
        saved[key] = {"size": win["size"], "position": win["position"]}
        msg("resize", "--id", wid, W, H)
        pos = msg("move", "--id", wid)  # read back where it ended up
        p = pos.get("Ok", {})
        p = p.get("Position", p) if isinstance(p, dict) else p
        if isinstance(p, dict):
            p = p.get("position") or [p.get("x"), p.get("y")]
        if not (isinstance(p, list) and len(p) == 2 and None not in p):
            p = win["position"]
        msg("camera", p[0], p[1] + DOCK_SHIFT)
        msg("zoom", 1)

    with open(STORE, "w") as f:
        json.dump(saved, f)
    return 0


if __name__ == "__main__":
    sys.exit(main())
