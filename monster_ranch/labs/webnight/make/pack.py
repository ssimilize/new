"""python labs/webnight/make/pack.py [toys crew cat gear plate]     raw shots (%TEMP%/webnight) and the monster of labs/webring -> pics/*.webp, make/frames.json
A row of frames.json: group, name, x, y, w, h, foot x, foot y, pixels for one stud (toys, gear) or for one body height (crew, cat)."""
import json, math, sys, tempfile
from pathlib import Path
from PIL import Image
here = Path(__file__).resolve().parent
root, raw, pics = here.parents[2], Path(tempfile.gettempdir()) / "webnight", here.parent / "pics"
TOYS = [("bounce", 14, 2.6), ("slide", 24, 5), ("wet", 15, 3), ("ring", 16, 5), ("throw", 16, 4), ("light", 18, 6), ("music", 18, 2.6), ("room", 26, 4)]  # as in scenes/toys.luau
KINDS = "Nib Pip Tub Vroom Snatch Dusty Drip Coat".split()
POSES = "stand walk1 walk2 walk3 walk4 suck laugh1 laugh2 fly yawn".split()
CATS = {1: 150, 2: 210, 3: 300, 4: 400}
file = here / "frames.json"
frames = json.loads(file.read_text()) if file.is_file() else {}


def cut(im, foot, unit, k):
    """What is there, smaller by k: (picture, foot x, foot y, unit)"""
    box = im.getchannel("A").point(lambda a: 255 if a > 8 else 0).getbbox()
    if min(box[0], box[1], im.width - box[2], im.height - box[3]) <= 0:
        print("  cut off at the edge", box)
    part = im.crop(box); size = (max(1, round(part.width * k)), max(1, round(part.height * k)))
    return part.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA"), (foot[0] - box[0]) * k, (foot[1] - box[1]) * k, unit * k


def foot(px, wide, mid, tilt, fov):
    """Where the point under the thing lies in a shot that looks at (0, mid, 0) from `tilt` degrees above, and pixels for a stud there"""
    far, t, f = wide / 2 / math.tan(math.radians(fov / 2)), math.radians(tilt), px / 2 / math.tan(math.radians(fov / 2))
    return (px / 2, px / 2 + f * mid * math.cos(t) / (far + mid * math.sin(t))), f / far


def sheet(name, group, parts, wide=2048, quality=82):
    x = y = row = 0; rows, places = [], []
    for title, (im, ax, ay, unit) in sorted(parts, key=lambda p: -p[1][0].height):
        if x + im.width > wide: x, y, row = 0, y + row + 3, 0
        places.append((im, x, y)); rows.append([group, title, x, y, im.width, im.height, round(ax, 1), round(ay, 1), round(unit, 3)]); x += im.width + 3; row = max(row, im.height)
    out = Image.new("RGBA", (max(p[1] + p[0].width for p in places), y + row))
    for im, px, py in places: out.paste(im, (px, py))
    out.save(pics / f"{name}.webp", quality=quality, method=6, alpha_quality=90); frames[name] = rows
    print(name, len(rows), out.size, (pics / f"{name}.webp").stat().st_size // 1024, "KB")


for want in sys.argv[1:] or ["toys", "crew", "cat", "gear", "plate"]:
    if want == "toys":
        shots, parts = sorted((raw / "toys").glob("*.png")), []
        for (act, wide, mid), png in zip(TOYS, shots):
            im = Image.open(png).convert("RGBA"); at, unit = foot(im.width, wide, mid, 34, 22); part = cut(im, at, unit, 1); part = cut(im, at, unit, min(1, 400 / max(part[0].size))); parts.append((act, part))
        if parts: sheet("toys", "toys", parts)
    if want == "crew":
        for kind in KINDS:
            folder = max((f for f in raw.glob("crew_*") if kind in f.name.split("_")[1:]), key=lambda f: f.stat().st_mtime, default=None)  # one run may hold several kinds: crew_Pip_Tub
            if not folder: print(kind, "not rendered"); continue
            all_, among = sorted(folder.glob("*.png")), folder.name.split("_")[1:]; shots = all_[among.index(kind) * len(POSES):][:len(POSES)]
            if len(all_) != len(POSES) * len(among): print(kind, len(all_), "shots in", folder.name); continue
            parts = []
            for pose, png in zip(POSES, shots):
                im = Image.open(png).convert("RGBA"); at, unit = foot(im.width, 2 * 40 * math.tan(math.radians(8.5)), 3.6, 30, 17); parts.append((f"{kind}.{pose}", cut(im, at, unit * 6.4, 0.8)))
            sheet(f"crew_{kind}", "crew", parts, 1200, 80)
    if want == "cat":
        old, parts = json.loads((root / "labs/webring/make/frames.json").read_text())["staticat"], []
        for form, tall in CATS.items():
            for pose in "stand blink hit air win1 giggle".split():
                i, x, y, w, h, ax, ay = old[str(form)]["frames"][pose]; im = Image.open(root / f"labs/webring/pics/staticat_{form}_{i}.webp").convert("RGBA").crop((x, y, x + w, y + h)); k = tall / old[str(form)]["tall"]
                parts.append((f"{form}.{pose}", (im.convert("RGBa").resize((round(w * k), round(h * k)), Image.LANCZOS).convert("RGBA"), ax * k, min(ay, h * 1.0) * k, tall)))
        sheet("cat", "cat", parts, 2048, 80)
    if want == "gear":
        shots, parts = sorted((raw / "gear").glob("*.png")), []
        for (name, wide, mid), png in zip(json.loads((here / "gear.json").read_text()), shots):
            im = Image.open(png).convert("RGBA"); at, unit = foot(im.width, wide, mid, 34, 22); part = cut(im, at, unit, 1); parts.append((name, cut(im, at, unit, min(1, 420 / max(part[0].size)))))
        if parts: sheet("gear", "gear", parts)
    if want == "plate":
        import numpy as np
        shots = sorted((raw / "plate").glob("*.png"))
        if not shots: continue
        im = Image.open(shots[-1]).convert("RGBA"); a = np.asarray(im).astype(np.float32) / 255; rgb, alpha = a[..., :3], a[..., 3:]
        grey = rgb.mean(-1, keepdims=True); rich = np.clip(grey + (rgb - grey) * 1.25, 0, 1)
        night = np.clip(rich ** 1.25 * np.array([0.40, 0.56, 1.02], np.float32) + np.array([0.02, 0.0, 0.07], np.float32), 0, 1)
        for name, c in (("night", night), ("day", np.clip(rich, 0, 1))):
            Image.fromarray((np.concatenate([c, alpha], -1) * 255).astype("uint8")).save(pics / f"plate_{name}.webp", quality=80, method=6); print(name, im.size, (pics / f"plate_{name}.webp").stat().st_size // 1024, "KB")
file.write_text(json.dumps(frames, separators=(",", ":")))
