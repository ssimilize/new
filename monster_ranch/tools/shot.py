#!/usr/bin/env python3
"""Pictures of the game without Roblox Studio: runs a scene in the Roblox mock and draws it in headless Chrome.

    python tools/shot.py selftest_parts                     core/tests/scenes/selftest_parts.luau
    python tools/shot.py ranch/barn --strip 4               systems/ranch/preview/barn.scene.luau, four shots a row
    python tools/shot.py some/file.luau --gif --size 568x320

Prints the path of every PNG (and of the strip and the GIF), or what went wrong. tools/snapshot/README.md says
how to write a scene. It queues by itself (tools/slot.py): the scene waits for its turn and for memory, then the browser does.
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from contextlib import contextmanager
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import slot as slots  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SNAPSHOT = ROOT / "tools/snapshot"
ART = Path("C:/Users/sim/Documents/monster ranch/monster-ranch-idle/art")
LUNE = Path.home() / ".rokit/bin/lune.exe"
LUNE_LIMIT, DRAW_LIMIT = 420, 420  # seconds after which a run is given up; long, because the PC is full


def find_scene(name: str) -> Path:
    given = Path(name)
    places = [given, ROOT / given, ROOT / f"core/tests/scenes/{name}.luau"]
    if "/" in name:
        system, scene = name.split("/", 1)
        places.append(ROOT / f"systems/{system}/preview/{scene}.scene.luau")
    for place in places:
        if place.is_file():
            return place.resolve()
    found = [p for p in ROOT.glob(f"systems/*/preview/{Path(name).name}.scene.luau")]
    if len(found) == 1:
        return found[0]
    known = sorted(p.stem for p in (ROOT / "core/tests/scenes").glob("*.luau"))
    known += sorted(f"{p.parts[-3]}/{p.name[:-11]}" for p in ROOT.glob("systems/*/preview/*.scene.luau"))
    sys.exit(f"there is no scene {name}. Known: {', '.join(known) or 'none'}")


def roblox_content() -> str:
    """The content folder of the newest Roblox on this PC: fonts and built-in pictures are read from there."""
    base = Path(os.environ.get("LOCALAPPDATA", "")) / "Roblox/Versions"
    found = [d / "content" for d in base.glob("version-*") if (d / "content/fonts/families/FredokaOne.json").is_file()]
    return str(max(found, key=lambda d: d.stat().st_mtime)) if found else ""


@contextmanager
def slot(kind: str, needs: float | None = None):
    """A place in the queue (slot.py) and the seconds it took to get it. A scene needs none when whoever started this program holds one."""
    began = time.time()
    if kind == "shot" and os.environ.get("SLOT_HELD"):
        yield None, 0.0
        return
    with slots.take(kind, say=kind == "shot", needs=needs) as place:
        yield place, time.time() - began


def run(args: list[str], limit: int, place=None, what: list[str] | None = None, **more) -> tuple[int, list[str]]:
    """Runs a program with a time limit; its whole family of processes ends with it. `what` names it for the list of sizes (slot.py)."""
    began = time.time()
    process = subprocess.Popen(
        args, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8",
        errors="replace", **more,
    )
    # stdin stays open until we are done: render.mjs closes its Chrome when it ends.
    lines: list[str] = []
    reader = threading.Thread(target=lambda: lines.extend(line.rstrip("\n") for line in process.stdout), daemon=True)
    reader.start()
    try:
        if slots.watch(process, limit, place, say=False) == 75:
            lines.append("#error this PC ran out of memory and the picture had to go: run it again later")
        if what:
            slots.remember("shot", what, process, began)
    except subprocess.TimeoutExpired:
        subprocess.run(["taskkill", "/F", "/T", "/PID", str(process.pid)], capture_output=True)
        lines.append(f"#error gave up after {limit} seconds")
        process.wait()
    except KeyboardInterrupt:
        subprocess.run(["taskkill", "/F", "/T", "/PID", str(process.pid)], capture_output=True)
        raise
    finally:
        try:
            process.stdin.close()
        except OSError:
            pass
    reader.join(timeout=5)
    return process.returncode, lines


def tell(lines: list[str]) -> bool:
    """Prints what a step had to say; true when it was an error."""
    bad = False
    for line in dict.fromkeys(lines):
        kind, _, text = line.partition(" ")
        if kind in ("#warn", "#error", "#print"):
            print(f"{kind[1:]}: {text}", flush=True)
            bad |= kind == "#error"
        elif not kind.startswith("#") and line.strip():
            print(line, flush=True)
    return bad


def make_strip(files: list[Path], labels: list[str], columns: int, out: Path) -> None:
    from PIL import Image, ImageDraw, ImageFont

    images = [Image.open(f).convert("RGB") for f in files]
    width, height = images[0].size
    each = min(width, max(420, 2400 // columns))
    tall = round(height * each / width)
    rows = (len(images) + columns - 1) // columns
    bar, gap = 24, 4
    sheet = Image.new("RGB", (columns * (each + gap) - gap, rows * (tall + bar + gap) - gap), (24, 24, 30))
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.load_default(15)
    for i, image in enumerate(images):
        x, y = i % columns * (each + gap), i // columns * (tall + bar + gap)
        sheet.paste(image.resize((each, tall), Image.LANCZOS), (x, y + bar))
        draw.text((x + 6, y + 3), labels[i], fill=(235, 235, 240), font=font)
    sheet.save(out)


def make_gif(files: list[Path], times: list[float], out: Path) -> None:
    from PIL import Image

    images = [Image.open(f).convert("RGB") for f in files]
    if images[0].width > 800:
        images = [i.resize((800, round(i.height * 800 / i.width)), Image.LANCZOS) for i in images]
    steps = [max(20, round(1000 * (b - a))) for a, b in zip(times, times[1:])]
    steps.append(steps[-1] if steps else 500)
    images[0].save(out, save_all=True, append_images=images[1:], duration=steps, loop=0)


def main() -> int:
    slots.polite()  # two cores stay free for the desktop app; lune and the browser inherit it
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("scene")
    parser.add_argument("--out", help="folder for the pictures (default: build/shots/<scene>)")
    parser.add_argument("--strip", type=int, metavar="N", help="shots a row in the strip (default 4; 0 = no strip)", default=4)
    parser.add_argument("--gif", action="store_true", help="also make a GIF, at the scene's own speed")
    parser.add_argument("--size", default="1136x640", help="the screen in points (default 1136x640; small phone 568x320)")
    parser.add_argument("--scale", type=float, help="pixels a point (default 2 below 700 points wide, else 1)")
    parser.add_argument("--limit", type=int, default=LUNE_LIMIT, help=f"seconds the scene may take (default {LUNE_LIMIT}); a tour of many places needs more")
    parser.add_argument("--time", action="store_true", help="say how long each step took")
    options = parser.parse_args()
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    try:
        width, height = (int(v) for v in options.size.lower().split("x"))
    except ValueError:
        parser.error("--size is <width>x<height>, for example 1136x640")
    scale = options.scale or (2 if width < 700 else 1)
    scene = find_scene(options.scene)
    name = scene.name.removesuffix(".luau").removesuffix(".scene")
    if scene.parts[-2] == "preview":
        name = f"{scene.parts[-3]}-{name}"
    out = Path(options.out).resolve() if options.out else ROOT / "build/shots" / name
    out.mkdir(parents=True, exist_ok=True)
    began = time.time()

    # Every run draws in a folder of its own, so two runs of one scene cannot mix their files.
    for left in Path(tempfile.gettempdir()).glob("mania-shot-*/"):  # of runs that were killed
        if left.is_dir() and began - left.stat().st_mtime > 4 * 3600:
            shutil.rmtree(left, ignore_errors=True)
    work = Path(tempfile.gettempdir()) / f"mania-shot-{os.getpid()}-{int(began * 1000)}"  # made when it is this run's turn: some wait an hour
    try:
        lune = str(LUNE if LUNE.is_file() else "lune")
        file = os.path.relpath(scene, ROOT).replace("\\", "/")
        what = ["scene", file, options.size]
        with slot("shot", slots.usual("shot", what)) as (place, waited):
            began += waited
            work.mkdir()
            code, lines = run([lune, "run", "scripts/scene", "--", file, work.as_posix(), str(width), str(height)], options.limit, place, what, cwd=ROOT)
        failed = tell(lines) or code != 0
        if code == 75:
            return 75
        if not (work / "scene.json").is_file():
            return 1
        ran = time.time()
        with slot("draw") as (place, waited):
            code, lines = run(["node", str(SNAPSHOT / "render.mjs"), str(work), str(scale), roblox_content(), str(ART)], DRAW_LIMIT, place)
        failed |= tell(lines) or code != 0
        drawn = time.time()

        shots = json.loads((work / "scene.json").read_text(encoding="utf-8"))["shots"]
        for old in out.glob(f"{name}*.png"):
            old.unlink(missing_ok=True)
        files, labels, times = [], [], []
        for i, shot in enumerate(shots):
            source = work / f"shot-{i}.png"
            if source.is_file():
                target = out / (f"{name}.png" if len(shots) == 1 else f"{name}-{i + 1:02}.png")
                shutil.move(source, target)
                files.append(target)
                labels.append(shot["label"])
                times.append(shot["time"])
                print(target.as_posix())
        if len(files) > 1:
            if options.strip > 0:
                strip = out / f"{name}-strip.png"
                make_strip(files, labels, min(options.strip, len(files)), strip)
                print(f"{strip.as_posix()}  (all {len(files)} in one)")
            if options.gif:
                gif = out / f"{name}.gif"
                make_gif(files, times, gif)
                print(gif.as_posix())
        if options.time:
            print(f"scene {ran - began:.1f} s, waited {waited:.1f} s, drawn {drawn - ran - waited:.1f} s, all {time.time() - began:.1f} s")
            print(next((line[6:] for line in lines if line.startswith("#info")), ""))
        return 1 if failed else 0
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
