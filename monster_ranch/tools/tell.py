"""Sends a word to the session that holds a lane now.

  python tools/tell.py hero-hair "the cape is committed"
  python tools/tell.py --who             every lane, its session and how long ago it was last seen

Not `yard msg lane:...`: our sessions are opened in the folder above the game, so the board files them under no game
and a word to a lane finds nobody (167 were lost on 23 December 2026). A word to the id of a session arrives, at its
next prompt or edit. A session that has finished its turn reads it only when something wakes it; the tool says so.
Sessions that have ended (archived ones) are passed over, also when they were seen later than the one that took their lane.
"""

import os
import sqlite3
import subprocess
import sys
import time
from pathlib import Path

YARD = Path.home() / ".shipyard"
QUIET = 6 * 60  # seconds without a sign of life: probably between two turns
HOUR = 3600  # who has been still for longer is never woken (the owner's rule): that lane needs a fresh session


def lanes() -> dict[str, tuple[str, float, str]]:
    board = sqlite3.connect((YARD / "board.db").as_uri() + "?mode=ro", uri=True, timeout=5)
    rows = board.execute(
        "SELECT lane, id, last_seen, title, cwd FROM sessions WHERE lane IS NOT NULL AND status != 'ended' ORDER BY last_seen"
    ).fetchall()
    found = {}
    for lane, sid, seen, title, cwd in rows:
        if "monster ranch" in (cwd or "") and time.time() - seen < HOUR:
            found[lane] = (sid, seen, title or "")
    return found


def main(args: list[str]) -> int:
    here = lanes()
    if args == ["--who"] or len(args) != 2:
        print(__doc__ if args != ["--who"] else "")
        for lane, (sid, seen, title) in sorted(here.items()):
            print(f"{lane:14} {sid[:8]}  {round((time.time() - seen) / 60):4} min  {title[:70]}")
        return 0 if args == ["--who"] else 2
    lane, text = args[0].removeprefix("lane:"), args[1]
    if lane not in here:
        print(f"nobody has held the lane {lane} in the last hour; there are: {', '.join(sorted(here))}")
        return 1
    sid, seen, _ = here[lane]
    done = subprocess.run([sys.executable, str(YARD / "bin" / "yard.py"), "msg", sid, text], capture_output=True, text=True, env=os.environ)
    if done.returncode:
        print((done.stderr or done.stdout).strip()[-300:])
        return done.returncode
    away = time.time() - seen
    print(f"{lane}: queued, read at its next prompt or edit" + (f" (quiet for {round(away / 60)} min: wake it if it has to know now)" if away > QUIET else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
