"""python labs/webring/make/bodies.py [line ...]     every monster in four bodies -> pics/<line>_<form>_<sheet>.webp and make/frames.json
Each body is taken from where the small ones stand: a kitten at its own height, a hill from far below."""
import json, math, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image
here = Path(__file__).resolve().parent
NAMES = "stand blink win1 win2 win3 wind hit yell ouch shock dizzy1 dizzy2 laugh1 laugh2 giggle sneak air".split()
LINES = "staticat budling inklet boolet yetikit gravitoad".split()
#        eye  far  middle angle  height of the body in the finished picture
BODY = {1: (0.55, 5.5, 0.55, 26, 400), 2: (0.42, 4.6, 0.58, 31, 540), 3: (0.20, 3.3, 0.62, 43, 680), 4: (0.10, 2.5, 0.68, 56, 800)}
WIDE = {"yetikit": {2: 44, 3: 56, 4: 66}}  # its hat needs a wider angle
# a pose that jumps out of the raw picture -> another whole one, turned by so many degrees (rolling over = the laughing one upside down)
SWAP = {("boolet", 1): {"win1": ("win3", 0), "laugh2": ("laugh1", 70), "giggle": ("win2", 0)}, ("boolet", 2): {"win1": ("win3", 0)},
        ("boolet", 3): {"win1": ("win3", 0), "ouch": ("yell", 0), "laugh1": ("win2", 170), "laugh2": ("win2", 95)},
        ("boolet", 4): {"win2": ("win1", 0), "win3": ("giggle", 0), "laugh1": ("win1", 170), "laugh2": ("win1", 95)}}  # win3: its door sinks into the wall
def body(line, form):
    eye, far, mid, fov, tall = BODY[form]
    return eye, far, mid, WIDE.get(line, {}).get(form, fov), tall
ORDER = "stand yell wind hit air blink ouch shock dizzy1 dizzy2 win1 win2 win3 giggle laugh1 laugh2 sneak".split()
SHEET = 2048
RAW, PX = 1100, 2  # points and pixels a point of the raw shot
SMALL, QUALITY = 0.5, 70  # the whole toy has to stay under 5 MB
UNSEEN = {"staticat": {"sneak"}}  # Mama never sneaks

def shoot(line):
    raw = Path(tempfile.gettempdir()) / f"webring/raw/{line}"
    if "--again" in sys.argv and len(list(raw.glob("*.png"))) == 4 * len(NAMES): return
    args = ",".join([line] + [str(v) for f in (1, 2, 3, 4) for v in body(line, f)[:4]])
    for _ in range(4):
        r = subprocess.run([sys.executable, str(here / "shots.py"), f"bodies:{args}", str(raw), "--size", f"{RAW}x{RAW}", "--scale", str(PX)], capture_output=True, text=True, encoding="utf-8")
        if r.returncode != 75: break
    if r.returncode: print(line, r.stdout[-600:], r.stderr[-300:])

def one(job):
    line, form = job
    eye, far, mid, fov, tall = body(line, form)
    raw = Path(tempfile.gettempdir()) / f"webring/raw/{line}"
    px = RAW * PX
    # where the feet are in the raw shot, and how many pixels one body height is there
    pitch = math.atan2(mid - eye, far); f = px / 2 / math.tan(math.radians(fov) / 2)
    up, ahead = -eye * math.cos(pitch) - far * math.sin(pitch), far * math.cos(pitch) - eye * math.sin(pitch)
    fx, fy, unit = px / 2, px / 2 - f * up / ahead, f / ahead
    files = sorted(raw.glob("*.png"))[(form - 1) * len(NAMES):]
    top = Image.open(files[0]).getchannel("A").point(lambda a: 255 if a > 6 else 0).getbbox()[1]
    tall = round(tall * SMALL)
    k, cuts = tall / (fy - top), {}  # as it stands it is `tall` pixels high, hat and all
    for name, png in zip(NAMES, files):
        im = Image.open(png).convert("RGBA")
        box = im.getchannel("A").point(lambda a: 255 if a > 6 else 0).getbbox()
        if not box: print("empty", line, form, name); continue
        cut = im.crop(box); size = (max(1, round(cut.width * k)), max(1, round(cut.height * k)))
        cuts[name] = (cut.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA"), round((fx - box[0]) * k), round((fy - box[1]) * k))
        if min(box[0], box[1], px - box[2], px - box[3]) <= 0: print(line, form, name, box, "CUT", "-> " + SWAP[line, form][name][0] if name in SWAP.get((line, form), {}) else "")
    for name, (other, turn) in SWAP.get((line, form), {}).items():
        cut, ax, ay = cuts[other]
        if turn:
            cut = cut.convert("RGBa").rotate(turn, Image.BICUBIC, expand=True).convert("RGBA"); cut = cut.crop(cut.getbbox()); ax, ay = cut.width // 2, cut.height
        cuts[name] = (cut, ax, ay)
    same = {name: other for name, (other, turn) in SWAP.get((line, form), {}).items() if not turn}
    # onto sheets, row by row; the frames of the beat itself come first
    out, sheets, x, y, row = {}, [Image.new("RGBA", (SHEET, SHEET))], 0, 0, 0
    for name in ORDER:
        if name not in cuts or name in same or name in UNSEEN.get(line, ()): continue
        cut, ax, ay = cuts[name]
        if x + cut.width > SHEET: x, y, row = 0, y + row + 4, 0
        if y + cut.height > SHEET: sheets.append(Image.new("RGBA", (SHEET, SHEET))); x = y = row = 0
        sheets[-1].paste(cut, (x, y))
        out[name] = [len(sheets) - 1, x, y, cut.width, cut.height, ax, ay]
        x += cut.width + 4; row = max(row, cut.height)
    for name, other in same.items(): out[name] = out[other]
    for i, sheet in enumerate(sheets):
        sheet = sheet.crop((0, 0, *sheet.getbbox()[2:]))
        sheet.save(here.parent / f"pics/{line}_{form}_{i}.webp", quality=QUALITY, method=6, alpha_quality=70)
    print(line, form, len(out), "frames,", len(sheets), "sheets", flush=True)
    return line, form, {"tall": tall, "sheets": len(sheets), "frames": out}

if __name__ == "__main__":
    lines = [a for a in sys.argv[1:] if not a.startswith("-")] or LINES
    file = here / "frames.json"
    mine = {}
    for line in lines:
        shoot(line)
        mine[line] = {str(form): one((line, form))[2] for form in (1, 2, 3, 4)}
    all_ = {**(json.loads(file.read_text()) if file.is_file() else {}), **mine}
    file.write_text(json.dumps(all_, separators=(",", ":")))
    used = {f"{l}_{f}_{i}.webp" for l, forms in all_.items() for f, d in forms.items() for i in range(d["sheets"])}
    old = [f.name for l in LINES for f in (here.parent / "pics").glob(f"{l}_*.webp") if f.name not in used]
    if old: print("no longer used, take them away:", " ".join(sorted(old)))
    files = list((here.parent / "pics").glob("*.webp"))
    print(len(files), "pictures", round(sum(f.stat().st_size for f in files) / 2**20, 1), "MB")
