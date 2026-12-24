"""
Heads in stills: each hairstyle in the colours it was drawn in, four sides large (front, half, side, back), one row each.

    python tools/slot.py look python systems/hero_hair/tools/heads.py <out> duskfall moonveil hat/propcap@bedhead ...
        style            a hairstyle; style:tint = in the studio's hair colour of that number
        slot/piece@hair  another head piece, on that hair
        =set             the head of a set (preview/looks/<set>.luau) with everything on it
    HH_VIEWS=0,3  only these of the eight views;   HH_SHEET=1  its sheet (art/hero/hair, art/hero/sets) below each row
    -> <temp>/monster_ranch_look/<out>.jpg, ready to be opened
"""
import os, pathlib, subprocess, sys, tempfile, time
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[3]
VIEWS = [int(v) for v in os.environ.get("HH_VIEWS", "0,1,2,3").split(",")]
WIDE = int(os.environ.get("HH_WIDE", "1500"))


def head(job, number, out):
    env, name, began = dict(os.environ), "heads_%s_%d" % (out, number), time.time()
    if job[0] == "=":
        look = job[1:]
    elif "/" in job:
        piece, _, hair = job.partition("@")
        env["HH_PIECE"] = piece
        if hair:
            env["HH_HAIR"] = "hair/" + hair
        look = "try"
    else:
        env["HH_STYLE"], _, tint = job.partition(":")
        if tint:
            env["HH_TINT"] = tint
        look = "style"
    done = subprocess.run(
        ["lune", "run", "systems/hero/tools/view", look, "head", name], cwd=ROOT, env=env, capture_output=True, text=True
    )
    print("%-28s %.0f s" % (job, time.time() - began), flush=True)
    path = ROOT / "build/shots" / (name + ".png")
    if done.returncode or not path.exists():
        print("FAILED", job, (done.stdout + done.stderr)[-700:].encode("ascii", "replace").decode())
        return []
    image = Image.open(path).convert("RGB")
    path.unlink()
    w, h = image.width // 4, image.height // 2
    row = Image.new("RGB", (w * len(VIEWS), h))
    for i, v in enumerate(VIEWS):
        row.paste(image.crop((v % 4 * w, v // 4 * h, v % 4 * w + w, v // 4 * h + h)), (i * w, 0))
    rows = [row]
    sheet = ROOT / "art/hero" / ("sets" if job[0] == "=" else "hair") / (job.partition(":")[0].strip("=") + ".jpg")
    if os.environ.get("HH_SHEET") and sheet.exists():
        sheet = Image.open(sheet).convert("RGB")
        rows.append(sheet.crop((0, 0, sheet.width, int(sheet.height * (0.56 if job[0] == "=" else 1)))))
    return [r.resize((WIDE, r.height * WIDE // r.width), Image.LANCZOS) for r in rows]


out, jobs = sys.argv[1], sys.argv[2:]
rows = [row for i, job in enumerate(jobs) for row in head(job, i, out)]
if rows:
    whole = Image.new("RGB", (WIDE, sum(r.height for r in rows)))
    y = 0
    for r in rows:
        whole.paste(r, (0, y))
        y += r.height
    folder = pathlib.Path(tempfile.gettempdir()) / "monster_ranch_look"
    folder.mkdir(exist_ok=True)
    whole.save(folder / (out + ".jpg"), quality=86)
    print(folder / (out + ".jpg"), whole.size)
sys.exit(0 if rows else 1)
