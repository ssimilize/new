"""Drawn targets for faces: many eyes, mouths or marks on one sheet, in the hand of our own hero. For our eyes only.

  python systems/hero_hair/tools/sheet.py eyes [--takes 1]        -> build/concepts/face/eyes_1.png ...
"""
import argparse, concurrent.futures as cf, re, subprocess, sys
from pathlib import Path

GAME = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(GAME / "tools"))
import concept  # noqa: E402

cc, slot = concept.cc, concept.slot
FIGURE = GAME / "build" / "shots" / "hero_face_ref.png"
HEAD = (
    "Include the attached image in the call, labelled in the prompt: 'Image 1: THE FACE. Keep exactly this head shape, the place and size of the eyes, the clean cartoon rendering with one dark ink line'. "
)
GRID = "A design sheet for a character creator, wide landscape picture: the same bald young cartoon hero's face from the front, bare forehead, no hair, repeated in an even grid of {grid}, all the same size, plenty of clear space, nothing cut off. "
END = (
    " RENDERING: crisp anime cartoon, one clean dark line, flat saturated colours, one hard shadow tone, big simple shapes that read when the face is as small as a thumbnail, no noise, no soft airbrush, no texture. "
    "Charming and appealing, for children of every kind. Original designs that resemble no existing character, series, game or brand. "
    "Plain light grey background, no text, no letters, no numbers, no labels, no logo, no border."
)
SHEETS = {
    "eyes": (
        "7 columns and 4 rows, 28 faces",
        "ONLY THE EYES DIFFER, each pair a clearly different SHAPE with its own upper lash line and its own colour of the iris: "
        "row 1: big star-bright eyes with a winged lash; perfectly round wide eyes; soft drooping puppy eyes; sharp upturned cat eyes; sleepy half closed eyes; proud narrow eyes with a flat lid; long elegant almond eyes. "
        "Row 2: tall oval doll eyes with separate lower lashes; tiny friendly dot eyes with a small light; eyes like big buttons without white; fierce slanted hero eyes; fox eyes, thin and curved upwards; wide sparkling eyes full of lights; calm eyes with straight heavy lids. "
        "Row 3: gentle eyes with a long soft lash; mischievous eyes with one corner up; big shy eyes looking up; square robot eyes that glow; eyes with a thick bold cartoon outline; eyes with three pointed lashes each; eyes with heavy double lids. "
        "Row 4: dragon eyes, golden with a slit; ghostly pale eyes with a bright rim; deep dreamy night eyes with a small galaxy; candy eyes in two colours; old-school very tall shiny eyes; round owl eyes with a ring; flower-lashed fairy eyes. ",
    ),
    "mouths": (
        "7 columns and 5 rows, 35 faces",
        "ALL WITH THE SAME EYES. ONLY MOUTH AND BROWS DIFFER. The first 20 faces show 20 different resting mouths, small and simple: a smile with one small fang; a plain soft smile; a cat mouth like a small w; a wide grin with a row of teeth; a big open smile; a smirk to one side; a tongue stuck out; "
        "a tiny o; a straight cool line; a pout; a smile with two fangs; a smile with a gap between the teeth; a wavy unsure line; puffed cheeks; a beak-like small point; lips with gloss; a shy crooked smile; a bubble gum bubble; a small moustache smile; a stitched rag doll mouth. "
        "The last 15 faces show 14 different brows: soft arches; thick and bold; thin and high; short round dots; straight and flat; angular lightning; angry V; worried; bushy; split brow with a gap; swirled ends; flame shaped; feathered; long elegant; star tipped. ",
    ),
    "marks": (
        "7 columns and 6 rows, 42 faces",
        "ALL WITH THE SAME EYES AND SMILE. ONLY THE PAINT ON THE FACE DIFFERS, big and bold: first 30 marks: a star under one eye; freckles over the nose; three whisker lines a cheek; a plaster on the nose; a heart on the cheek; a lightning bolt over one eye; a teardrop; two war stripes a cheek; fox marks in red beside the eyes; a crescent moon on the forehead; "
        "sun rays round one eye; a round blush sticker on each cheek; small scales on the cheeks; a paw print; a flower; a stitched seam; a painted butterfly around one eye; a snowflake; a flame on each cheek; a wave; a leaf; a third eye closed; a crack like porcelain; a circuit line; glitter dots; a clown diamond; a beauty spot; music note; a honey drop; a rainbow stripe. "
        "Last 12 make-up looks: rose eyeshadow; blue shimmer eyeshadow; golden winged liner; dark panda eyes; coral lips and cheeks; ice frost on lids; sunset gradient lids; neon double liner; violet smoky lids with violet lips; pearls along the brows; strong cat liner; peach cheeks and nose. ",
    ),
}


def paint(name, take):
    out = concept.TAKES / "face" / f"{name}_{take}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    grid, brief = SHEETS[name]
    text = cc.DRIVER.format(refs=HEAD) + GRID.format(grid=grid) + brief + END
    cmd = f'codex exec --ignore-user-config --skip-git-repo-check -m gpt-6-luna -c model_reasoning_effort=max -s read-only --image "{FIGURE}" -- -'
    with slot.take("codex"):
        try:
            done = subprocess.run(cmd, input=text, cwd=out.parent, shell=True, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=cc.TIMEOUT)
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


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("names", nargs="+")
    ap.add_argument("--takes", type=int, default=1)
    ap.add_argument("--first", type=int, default=1)
    a = ap.parse_args()
    jobs = [(n, t) for n in a.names for t in range(a.first, a.first + a.takes)]
    with cf.ThreadPoolExecutor(3) as pool:
        for line in pool.map(lambda j: paint(*j), jobs):
            print(line.encode("ascii", "replace").decode(), flush=True)
