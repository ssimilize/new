"""A drawn target for a piece of the hero: our own small hero, four times in one row, wearing it. Painted with Codex.

  python tools/concept.py wings/ember "great wings of slow flame, three long tongues a side, dark red roots, gold tips" [--takes 2]
  python tools/concept.py wings/ember --fix 1 --ask "the wings are too thin seen from the side" --takes 1 --first 3
  python tools/concept.py wings/ember --keep 3          take 3 is the target: art/hero/wings/ember.jpg

The takes land in build/concepts/<slot>/<id>_<take>.png. The figure comes from a picture of the real hero (build/shots/hero_concept_ref.png, made anew with
`lune run systems/hero/tools/view storm turn hero_concept_ref`), so that measures and hand stay ours. For our eyes only: nothing of it goes into the game.
Designs are our own (design/HERO.md, section 11): describe shapes, colours and a mood, never a character, a show, a game or a brand.
"""
import argparse
import concurrent.futures as cf
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
GAME = HERE.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(GAME.parent / "monster-ranch-idle" / "tools" / "meshy" / "roster"))
import codex_concept as cc  # noqa: E402
import slot  # noqa: E402

FIGURE = GAME / "build" / "shots" / "hero_concept_ref.png"
TAKES = GAME / "build" / "concepts"
KEPT = GAME / "art" / "hero"

OURS = (
    "Include the attached image in the call, labelled in the prompt: 'Image 1: THE FIGURE. Keep exactly this small hero: the same proportions (very big head, short body, big round hands and shoes), the same face, "
    "the same four views in the same order and turned the same way, the same clean cartoon rendering. Change only what the brief describes'. "
)
FIXED = (
    "Include the attached image in the call, labelled in the prompt: 'Image 1: THE SHEET TO CORRECT. Keep the layout, the figure, the four views, the colours and the rendering; change only what the brief says'. "
)
SHEET = (
    "A character TURNAROUND for a 3D modeller, wide landscape picture: the same small anime hero shown four times in one row, at exactly the same scale, on the same ground line, in the same calm standing pose: "
    "exact FRONT view, THREE-QUARTER FRONT view, exact SIDE view, exact BACK view. Everything he or she wears is the same in all four and sits at the same heights. Clear space between the four, nothing cut off, nothing overlapping. "
)
HAND = (
    " RENDERING: crisp cartoon, one clean dark ink line of even strength around every shape, flat saturated colours, one hard painted shadow tone and one light tone per colour, big simple readable shapes with thickness that can be "
    "built from few polygons, no noise, no texture, no soft airbrush, no tiny ornaments. The silhouette alone must tell what it is. "
    "An original design that resembles no existing character, series, game or brand. "
)
END = " Clean flat light grey background, no ground, no shadow on the ground, no props, no perspective distortion, no text, no letters, no labels, no arrows, no logo, no border."


def paint(path, brief, take, fix, ask):
    kind, name = path.split("/")
    out = TAKES / kind / f"{name}_{take}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    if fix:
        look = TAKES / kind / f"{name}_{fix}.png"
        text = cc.DRIVER.format(refs=FIXED) + "Repaint this four-view turnaround, same layout, same hero, and correct only this: " + ask + HAND + END
    else:
        look = FIGURE
        text = cc.DRIVER.format(refs=OURS) + SHEET + "NEW ON THE HERO: " + brief + HAND + END
    if not look.exists():
        return f"{out.stem}: {look} is missing"
    cmd = f'codex exec --ignore-user-config --skip-git-repo-check -m gpt-6-luna -c model_reasoning_effort=max -s read-only --image "{look}" -- -'
    with slot.take("codex"):
        try:
            done = subprocess.run(
                cmd, input=text, cwd=out.parent, shell=True, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=cc.TIMEOUT
            )
        except subprocess.TimeoutExpired:
            return f"{out.stem}: timed out"
    log = done.stdout + "\n" + done.stderr
    session = re.search(r"session id: ([0-9a-f-]+)", log)
    made = sorted((cc.CODEX_IMAGES / session.group(1)).glob("*.png"), key=lambda f: f.stat().st_mtime) if session else []
    if not made:
        return f"{out.stem}: no picture. {log[-400:]}"
    picture = cc.Image.open(made[-1]).convert("RGB")
    picture.save(out)
    return f"{out} {picture.size}"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("path", help="<slot>/<id>")
    ap.add_argument("brief", nargs="?", default="")
    ap.add_argument("--takes", type=int, default=2)
    ap.add_argument("--first", type=int, default=1)
    ap.add_argument("--fix", type=int)
    ap.add_argument("--ask", default="")
    ap.add_argument("--keep", type=int)
    a = ap.parse_args()
    if a.keep:
        kind, name = a.path.split("/")
        picture = cc.Image.open(TAKES / kind / f"{name}_{a.keep}.png").convert("RGB")
        home = KEPT / kind / f"{name}.jpg"
        home.parent.mkdir(parents=True, exist_ok=True)
        wide = min(1600, picture.width)
        picture.resize((wide, round(picture.height * wide / picture.width)), cc.Image.LANCZOS).save(home, quality=86)
        print(home)
        return
    if not (a.brief or a.fix):
        ap.error("say what the hero wears")
    with cf.ThreadPoolExecutor(3) as pool:
        for line in pool.map(lambda take: paint(a.path, a.brief, take, a.fix, a.ask), range(a.first, a.first + a.takes)):
            print(line.encode("ascii", "replace").decode(), flush=True)


if __name__ == "__main__":
    main()
