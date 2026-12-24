"""Pictures of the chapter "Live on a giant": the real ones from labs/wildpics/out, and the laughing house as a cut-out.
Run from monster_ranch: python design/wild/page/make/home.py"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SRC, IMG = Path("labs/wildpics/out"), Path("design/wild/page/img")
for name in ("home_on_a_back", "pocket_house", "jungle_of_grass", "patchwork"):
    im = Image.open(SRC / f"{name}.jpg").convert("RGB")
    im.thumbnail((1600, 1600), Image.LANCZOS)
    for q in range(88, 50, -4):
        im.save(IMG / f"{name}.webp", quality=q, method=6)
        if (IMG / f"{name}.webp").stat().st_size < 290_000:
            break
    print(name, im.size, (IMG / f"{name}.webp").stat().st_size // 1024, "KB")

# the large house of pocket_house.jpg, twice as large: all points below are in this picture
im = Image.open(SRC / "pocket_house.jpg").convert("RGB").crop((780, 130, 1400, 720)).resize((1240, 1180), Image.LANCZOS)
# a light flies in front of the roof, a leaf in front of the wall: both get the colour that is behind them
for shape, spot in [
    ([(128, 505), (236, 505), (236, 575), (150, 606), (128, 606)], (255, 480)),
    ([(196, 860), (262, 870), (266, 1010), (206, 1016)], (290, 940)),
]:
    colour = im.crop((spot[0] - 5, spot[1] - 5, spot[0] + 5, spot[1] + 5)).resize((1, 1), Image.BOX).getpixel((0, 0))
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).polygon(shape, fill=255)
    im.paste(colour, (0, 0), mask.filter(ImageFilter.GaussianBlur(5)))
line = [(54, 648), (189, 329), (472, 60), (822, 73), (842, 100), (833, 232), (903, 318), (1132, 450), (1176, 566), (978, 634),
        (1000, 695), (1048, 858), (1052, 1108), (640, 1116), (222, 1106), (200, 850), (220, 736), (128, 736)]
mask = Image.new("L", im.size, 0)
ImageDraw.Draw(mask).polygon(line, fill=255)
ImageDraw.Draw(im).line(line + line[:2], fill=(16, 28, 58), width=13, joint="curve")
mask = mask.filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(1.2))
im.putalpha(mask)
im = im.crop((46, 50, 1186, 1124)).resize((912, 859), Image.LANCZOS)
im.save(IMG / "house.webp", quality=88, method=6)
print("house", im.size, (IMG / "house.webp").stat().st_size // 1024, "KB")

# the blanket on the first day: three lands lie open, six are still under cloud. The clouds are painted in here, the rest is the picture
import random

X = [[(450, 150), (690, 158), (952, 165), (1195, 163)], [(362, 283), (650, 290), (965, 295), (1262, 298)], [(235, 472), (608, 480), (970, 492), (1332, 500)], [(45, 765), (500, 785), (1000, 815), (1480, 850)]]
big = Image.open(SRC / "patchwork.jpg").convert("RGB").resize((3200, 1800), Image.LANCZOS)
rnd = random.Random(4)
for r, c in [(0, 0), (0, 1), (0, 2), (1, 2), (2, 0), (2, 2)]:  # from far to near; open: Plush (1, 0), Toon (1, 1), Jelly (2, 1)
    a, b, d, e = X[r][c], X[r][c + 1], X[r + 1][c + 1], X[r + 1][c]
    puffs = []
    for i in range(5):
        for k in range(5):
            u, v = (k + .5) / 5 + rnd.uniform(-.04, .04), (i + .4) / 5
            x = (a[0] * (1 - u) + b[0] * u) * (1 - v) + (e[0] * (1 - u) + d[0] * u) * v
            y = (a[1] * (1 - u) + b[1] * u) * (1 - v) + (e[1] * (1 - u) + d[1] * u) * v
            wide = (b[0] - a[0]) * (1 - v) + (d[0] - e[0]) * v
            puffs.append((x, y - wide * (.13 if r == 0 and i == 0 else .05), wide * rnd.uniform(.14, .18)))
    for grow, colour, down in [(1.04, (120, 186, 220), 8), (1.0, (226, 244, 252), 0), (.86, (255, 255, 255), -8)]:
        layer = ImageDraw.Draw(big)
        for x, y, s in puffs:
            layer.ellipse([2 * (x - s * grow), 2 * (y - s * .74 * grow + down), 2 * (x + s * grow), 2 * (y + s * .74 * grow + down)], fill=colour)
big.resize((1600, 900), Image.LANCZOS).save(IMG / "three_lands.webp", quality=84, method=6)
print("three_lands", (IMG / "three_lands.webp").stat().st_size // 1024, "KB")
