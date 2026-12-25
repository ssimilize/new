"""Fills systems/<id>/preview/preview.json from the newest pictures of build/shots, for `yard preview` (gate M1.3).

  python tools/previews.py                 every system that is in building or done
  python tools/previews.py ring hold       only these
  python tools/previews.py --list          writes nothing: which pictures are older than the code, and the scenes to draw again

A picture is never called fresher than it is: preview.json gets the time of its newest picture, so `yard status` and the
page keep saying STALE as long as a file under src/ is younger. Small copies go to build/previews (not in git).
A system whose preview is made by hand (hero_studio, pulse) or by preview/make.luau is left alone.
"""
import json
import os
import re
import sys
import time

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = os.path.join(ROOT, "build", "shots")
OUT = os.path.join(ROOT, "build", "previews")
MOST = 6  # pictures of one system on the page
BY_HAND = {"hero_studio", "pulse"}

# Whose pictures show it when it has no scene of its own.
ALSO = {
    "bag": ["home-gains"],
    "big": ["walk-walk", "mount-ride", "mount-high"],
    "burrow": ["tasks-insides", "tasks-through"],
    "made": ["work-places"],
    "made_more": ["made-made", "work-places"],
    "hero_hair": ["hero_studio-studio_paint", "hero_studio-wild_first"],
    "village": ["home-ranch"],
    "powers": ["clouds-wool"],
    "leap": ["mount-high"],
}


def newest_source(system: str) -> float:
    best = 0.0
    for base, _, files in os.walk(os.path.join(ROOT, "systems", system, "src")):
        for name in files:
            best = max(best, os.path.getmtime(os.path.join(base, name)))
    return best


def picture(folder: str) -> str | None:
    """The strip of a scene, or its only picture."""
    for name in (f"{folder}-strip.png", f"{folder}.png", "strip.png"):
        path = os.path.join(SHOTS, folder, name)
        if os.path.isfile(path) and os.path.getsize(path) > 2000:
            return path
    return None


def words(folder: str, system: str) -> str:
    """What the scene says about itself in its first comment, else its name."""
    scene = folder.split("-", 1)[-1]
    path = os.path.join(ROOT, "systems", folder.split("-", 1)[0], "preview", f"{scene}.scene.luau")
    if os.path.isfile(path):
        with open(path, encoding="utf-8") as file:
            head = file.read(900)
        found = re.search(r"--\[\[\s*(.+?)(?:\n\s*\n|\]\]|\. )", head, re.S) or re.search(r"^--\s*(.+)$", head, re.M)
        if found:
            text = " ".join(found.group(1).split())
            if 8 < len(text) < 260:
                return text
    return f"{system}: {scene.replace('_', ' ')}"


def main() -> int:
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    only_list = "--list" in sys.argv
    have = [d for d in os.listdir(SHOTS) if "-" in d] if os.path.isdir(SHOTS) else []
    old, none, fresh = [], [], 0
    for system in sorted(os.listdir(os.path.join(ROOT, "systems"))):
        path = os.path.join(ROOT, "systems", system, "system.json")
        if not os.path.isfile(path) or (names and system not in names) or system in BY_HAND:
            continue
        with open(path, encoding="utf-8") as file:
            meta = json.load(file)
        folder = os.path.join(ROOT, "systems", system, "preview")
        if meta.get("status") not in ("building", "done") or os.path.isfile(os.path.join(folder, "make.luau")):
            continue
        source = newest_source(system)
        rows = []
        for shot in [d for d in have if d.split("-", 1)[0] == system] + ALSO.get(system, []):
            found = picture(shot)
            if found:
                rows.append((os.path.getmtime(found), shot, found))
        rows.sort(reverse=True)
        rows = rows[:MOST]
        if not rows:
            none.append(system)
            continue
        if rows[0][0] + 2 < source:
            old.append(f"{system} (newest picture {time.strftime('%H:%M', time.localtime(rows[0][0]))}, code "
                       f"{time.strftime('%H:%M', time.localtime(source))}): {rows[0][1]}")
        else:
            fresh += 1
        if only_list:
            continue
        items = []
        os.makedirs(os.path.join(OUT, system), exist_ok=True)
        os.makedirs(folder, exist_ok=True)
        for when, shot, found in rows:
            small = os.path.join(OUT, system, f"{shot}.jpg")
            if not os.path.isfile(small) or os.path.getmtime(small) < when:
                image = Image.open(found).convert("RGB")
                image.thumbnail((1500, 2600))
                image.save(small, quality=80)
            stamp = time.strftime("%d %b %H:%M", time.localtime(when))
            late = "" if when + 2 >= source else ", older than the code"
            items.append({"kind": "image", "file": os.path.relpath(small, folder).replace("\\", "/"),
                          "caption": f"{words(shot, system)} ({stamp}{late})"})
        manifest = os.path.join(folder, "preview.json")
        with open(manifest, "w", encoding="utf-8", newline="\n") as file:
            json.dump({"title": meta.get("name") or system, "summary": meta.get("purpose") or "",
                       "generated_at": time.strftime("%Y-%m-%d %H:%M", time.localtime(rows[0][0])), "items": items},
                      file, ensure_ascii=False, indent=2)
            file.write("\n")
        os.utime(manifest, (rows[0][0], rows[0][0]))
    print(f"{fresh} fresh, {len(old)} older than their code, {len(none)} without a picture")
    for row in old:
        print("  old: " + row)
    if none:
        print("  none: " + ", ".join(none))
    return 0


if __name__ == "__main__":
    sys.exit(main())
