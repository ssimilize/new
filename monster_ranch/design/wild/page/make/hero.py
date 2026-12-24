"""The hero's finished outfits, cut out of the tailors' own sheets: python design/wild/page/make/hero.py (run from monster_ranch)
-> img/hero_<set>.webp, img/hero_photo.webp, img/cat_4_stand.webp"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

IMG = Path("design/wild/page/img")
# name, sheet, part of it (left, top, right, bottom in shares), how far away a loose piece may float
SETS = [(n, f"build/shots/hw_{n}_sheet.png", (0, 0, 0.25, 1), 6) for n in ("dragonlord", "firstcheese", "foxlantern", "tinyterror")] + [
    ("pawcorps", "build/shots/hw_pawcorps_sheet.png", (0, 0, 0.235, 1), 6),
    ("pilotzero", "build/shots/hw_pilotzero_sheet.png", (0, 0, 0.2466, 1), 6),
    ("awake", "build/tailor/pz_moonpatrol.png", (0.38, 0.5, 0.65, 1), 6),
]


def cut(im, near):
    """Everything in the flat grey of the sheet goes, also between arm and body; only the largest piece and what is near it stays."""
    a = np.asarray(im.convert("RGB")).astype(int)
    grey = a[3, 3]
    back = np.abs(a - grey).max(axis=2) <= 5
    lab, n = ndimage.label(back)
    size = np.bincount(lab.ravel())
    back = np.isin(lab, [i for i in range(1, n + 1) if size[i] > 60])
    body = ~back
    lab, n = ndimage.label(ndimage.binary_dilation(body, iterations=near) if near else body)
    size = np.bincount(lab.ravel())
    body &= lab == 1 + np.argmax(size[1:])
    body = ndimage.binary_erosion(body, iterations=1)
    im = im.convert("RGB").copy()
    im.putalpha(Image.fromarray((body * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(0.8)))
    return im.crop(im.getchannel("A").getbbox())


for name, file, part, near in SETS:
    im = Image.open(file)
    if im.mode == "RGBA":
        base = Image.new("RGBA", im.size, (218, 218, 220, 255))
        base.alpha_composite(im)
        im = base
    w, h = im.size
    im = cut(im.crop((int(part[0] * w), int(part[1] * h), int(part[2] * w), int(part[3] * h))), near)
    im.save(IMG / f"hero_{name}.webp", quality=90, method=6)
    print(name, im.size)

# the photo: only the person, never the name below it
im = Image.open("build/shots/hero_studio-studio_photo/hero_studio-studio_photo-02.png").convert("RGB").crop((345, 36, 805, 496))
im.save(IMG / "hero_photo.webp", quality=88, method=6)
cat = Image.open("labs/webring/pics/staticat_4_0.webp").convert("RGBA")
cat.putalpha(cat.getchannel("A").point(lambda a: 0 if a < 90 else min(255, int((a - 90) * 1.55))))
cat = cat.crop(cat.getchannel("A").getbbox())
cat.thumbnail((620, 620), Image.LANCZOS)
cat.save(IMG / "cat_4_stand.webp", quality=86, method=6)
print("cat", cat.size)
