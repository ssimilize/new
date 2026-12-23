"""Paints a world's sky without Studio and shows it: the whole panorama, what a player sees in six directions (from the
six faces, so a wrong fold shows), and the sun, calm, laughing and in a Fever.

    python tools/sky.py toon                 build/sky/toon.png
    python tools/sky.py toon moon foil       several at once
    python tools/sky.py all --side 256       at the lowest quality
    python tools/sky.py moon:3               zone 3 of the Deep Sky
    python tools/sky.py all --suns           build/sky/suns.png: every sun calm, laughing and in a Fever
"""

import argparse
import pathlib
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
WORLDS = ["toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon", "shrine", "neon", "comic", "kaiju"]
SIDES = {"Front": 0, "Left": 90, "Back": 180, "Right": 270}  # degrees of azimuth in the middle of each
VIEWS = [("ahead", 0, 12), ("right", 90, 12), ("behind", 180, 12), ("left", 270, 12), ("up", 30, 62), ("down", 0, -52)]


def picture(path, wide, tall):
    return np.frombuffer(path.read_bytes(), np.uint8).reshape(tall, wide, 4)


def sample(face, u, v):
    """Smooth between the pixels; u and v from -1 to 1, v up."""
    side = face.shape[0]
    x = np.clip((u + 1) / 2 * side - 0.5, 0, side - 1.001)
    y = np.clip((1 - v) / 2 * side - 0.5, 0, side - 1.001)
    ix, iy = x.astype(int), y.astype(int)
    fx, fy = (x - ix)[..., None], (y - iy)[..., None]
    f = face[..., :3].astype(np.float32)
    return (f[iy, ix] * (1 - fx) + f[iy, ix + 1] * fx) * (1 - fy) + (f[iy + 1, ix] * (1 - fx) + f[iy + 1, ix + 1] * fx) * fy


def view(faces, az, el, wide, tall, fov=74):
    """What a camera sees that looks to an azimuth and an elevation."""
    half = np.tan(np.radians(fov / 2))
    px, py = np.meshgrid((np.arange(wide) + 0.5) / tall * 2 - wide / tall, 1 - (np.arange(tall) + 0.5) / tall * 2)
    a, e = np.radians(az), np.radians(el)
    ahead = np.array([np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)])
    right = np.array([np.cos(a), 0, np.sin(a)])
    up = np.cross(right, ahead)
    d = ahead + px[..., None] * half * right + py[..., None] * half * up
    x, y, z = d[..., 0], d[..., 1], d[..., 2]
    out = np.zeros((tall, wide, 3), np.float32)
    flat = np.maximum(np.abs(x), np.abs(z))
    level = np.abs(y) <= flat
    way = np.degrees(np.arctan2(x, -z)) % 360
    for name, middle in SIDES.items():
        turn = (way - middle + 180) % 360 - 180
        here = level & (np.abs(turn) <= 45.0001)
        t = np.radians(turn[here])
        out[here] = sample(faces[name], np.tan(t), y[here] / (np.hypot(x[here], z[here]) * np.cos(t)))
    here = ~level & (y > 0)
    out[here] = sample(faces["Up"], -z[here] / y[here], x[here] / y[here])  # turned as in Canvas:_cap
    here = ~level & (y <= 0)
    out[here] = sample(faces["Down"], z[here] / y[here], x[here] / y[here])
    return Image.fromarray(np.clip(out + 0.5, 0, 255).astype(np.uint8))


def sun(folder, layers, size, back, mood):
    """The layers of the sun over a colour of its sky."""
    most = 2.6
    unit = size / most
    image = Image.new("RGBA", (size, size), back + (255,))
    for _, name, pixels, scale, x, y, clear, tilt, when in layers:
        laugh = name.endswith("_laugh")
        if laugh != (mood == "laugh" and any(l[1] == name.replace("_laugh", "") + "_laugh" for l in layers) and laugh):
            continue
        if not laugh and mood == "laugh" and any(l[1] == name + "_laugh" for l in layers):
            continue
        if when == "fever" and mood != "fever":
            continue
        part = Image.fromarray(picture(folder / f"sun_{name}.rgba", pixels, pixels))
        wide = max(1, round(scale * unit))
        if wide > size:
            cut = pixels * (1 - size / wide) / 2
            part = part.crop((round(cut), round(cut), round(pixels - cut), round(pixels - cut)))
            wide = size
        part = part.resize((wide, wide), Image.LANCZOS)
        if tilt:
            part = part.rotate(-tilt, Image.BICUBIC)
        if clear:
            part.putalpha(part.getchannel("A").point(lambda a: round(a * (1 - clear))))
        at = (round(size / 2 + x * unit / 2 - wide / 2), round(size / 2 - y * unit / 2 - wide / 2))
        over = Image.new("RGBA", image.size, (0, 0, 0, 0))
        over.paste(part, at)
        image = Image.alpha_composite(image, over)
    return image.convert("RGB")


def paint(what, side, suns=False):
    folder = ROOT / "build" / "sky" / what.replace(":", "_")
    folder.mkdir(parents=True, exist_ok=True)
    done = subprocess.run(
        ["lune", "run", "scripts/sky", "--", what, str(side), folder.as_posix()],
        cwd=ROOT,
        capture_output=True,
        text=True,
        encoding="utf8",
        errors="replace",
    )
    if done.returncode != 0:
        return what, None, (done.stdout + done.stderr)[-3000:]
    layers, notes, wide = [], [], side * 4
    for line in done.stdout.splitlines():
        word = line.split()
        if word[0] == "#layer":
            layers.append((int(word[1]), word[2], int(word[3]), *map(float, word[4:9]), word[9]))
        elif word[0] == "#time":
            notes.append(line[6:])
        elif word[0] != "#size" and word[0] != "#sun":
            notes.append(line)
    layers.sort(key=lambda l: l[0])
    pano = Image.fromarray(picture(folder / "pano.rgba", wide, wide // 2)).convert("RGB")
    faces = {n: picture(folder / f"{n}.rgba", side, side) for n in SIDES}
    for name in ("Up", "Down"):
        faces[name] = picture(folder / f"{name}.rgba", side // 2, side // 2)

    # Azimuth 0 in the middle of the panorama.
    middle = Image.new("RGB", pano.size)
    middle.paste(pano.crop((wide // 2, 0, wide, wide // 2)), (0, 0))
    middle.paste(pano.crop((0, 0, wide // 2, wide // 2)), (wide // 2, 0))
    middle.save(folder / "pano.png")
    sheet = Image.new("RGB", (1920, 1660), (18, 18, 24))
    sheet.paste(middle.resize((1440, 720), Image.LANCZOS), (0, 0))
    back = middle.getpixel((wide // 2, wide // 8))
    for i, mood in enumerate(("calm", "laugh", "fever")):
        sheet.paste(sun(folder, layers, 480, back, mood).resize((480, 480)).crop((0, 120, 480, 360)), (1440, i * 240))
    if suns:
        row = Image.new("RGB", (1500, 500))
        for i, mood in enumerate(("calm", "laugh", "fever")):
            row.paste(sun(folder, layers, 500, back, mood), (i * 500, 0))
        row.save(folder / "suns.png")
        return what, folder / "suns.png", "; ".join(notes)
    draw = ImageDraw.Draw(sheet)
    for i, (name, az, el) in enumerate(VIEWS):
        shot = view(faces, az, el, 1280, 940)
        shot.save(folder / f"{name}.png")
        at = (i % 3 * 640, 720 + i // 3 * 470)
        sheet.paste(shot.resize((640, 470), Image.LANCZOS), at)
        draw.text((at[0] + 8, at[1] + 6), name, fill=(255, 255, 255), stroke_width=2, stroke_fill=(0, 0, 0))
    out = ROOT / "build" / "sky" / (what.replace(":", "_") + ".png")
    sheet.save(out)
    return what, out, "; ".join(notes)


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("worlds", nargs="+")
    parser.add_argument("--side", type=int, default=512, help="pixels along the edge of a face")
    parser.add_argument("--suns", action="store_true")
    options = parser.parse_args()
    wanted = WORLDS if options.worlds == ["all"] else options.worlds
    failed = False
    rows = []
    with ThreadPoolExecutor(3) as pool:
        side = 64 if options.suns else options.side
        for what, out, notes in pool.map(lambda w: paint(w, side, options.suns), wanted):
            rows.append(out)
            failed = failed or out is None
            print(f"{what}: {out.relative_to(ROOT).as_posix() if out else 'FAILED'}  {notes}")
    if options.suns and not failed:
        # Two worlds a row.
        sheet = Image.new("RGB", (1500, 250 * ((len(rows) + 1) // 2)), (18, 18, 24))
        for i, row in enumerate(rows):
            sheet.paste(Image.open(row).resize((750, 250), Image.LANCZOS), (i % 2 * 750, i // 2 * 250))
        sheet.save(ROOT / "build" / "sky" / "suns.png")
        print("build/sky/suns.png")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
