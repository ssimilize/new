"""A land from above, with everything a rail has to keep clear of: python systems/train/tools/map.py toon build/labs/train_toon.png"""
import json, subprocess, sys
from PIL import Image, ImageDraw

land, out = sys.argv[1], sys.argv[2]
if "--draw" not in sys.argv:  # only draw again what route.py has written
    subprocess.run(["lune", "run", "systems/train/tools/map", "--", land, out + ".json"], check=True)
d = json.load(open(out + ".json", encoding="utf-8"))
K, n = 1.4, int(1300 / d["step"]) + 1
img = Image.new("RGB", (n, n))
top = max(d["h"])
for i, (h, road) in enumerate(zip(d["h"], d["road"])):
    c = (70, 150, 220) if h < 0 else tuple(int(a + (b - a) * min(1, h / 70)) for a, b in zip((120, 190, 90), (250, 250, 235)))
    if d["over"][i] > 1:
        c = (150, 110, 170)
    img.putpixel((i % n, i // n), (225, 190, 130) if road else c)
img = img.resize((int(1300 * K), int(1300 * K)), Image.BICUBIC)
p = ImageDraw.Draw(img)
at = lambda x, z: ((x + 650) * K, (z + 650) * K)


def ring(x, z, r, colour, text="", fill=None):
    u, v = at(x, z)
    p.ellipse((u - r * K, v - r * K, u + r * K, v + r * K), outline=colour, fill=fill, width=2)
    if text:
        p.text((u + 3, v - 5), text, fill=(0, 0, 0))


for v in range(-600, 601, 100):
    p.line((*at(v, -650), *at(v, 650)), fill=(0, 0, 0) if v == 0 else (90, 110, 90), width=1)
    p.line((*at(-650, v), *at(650, v)), fill=(0, 0, 0) if v == 0 else (90, 110, 90), width=1)
    p.text(at(v, -650), str(v), fill=(0, 0, 0))
    p.text(at(-650, v), str(v), fill=(0, 0, 0))
for t in d["things"]:
    big = t["natural"] >= 2
    ring(t["x"], t["z"], t["wide"] / 2, (200, 60, 0) if big else (120, 90, 60), t["recipe"].split("/")[1][:9] if big else "", (255, 150, 60) if big else None)
COL = dict(home=(255, 0, 255), hill=(160, 0, 0), bed=(255, 0, 255), clear=(0, 90, 255), square=(0, 0, 160))
for s in d["spots"]:
    ring(s["x"], s["z"], 60 if s["kind"] == "home" else s["r"], COL.get(s["kind"], (0, 0, 0)), s["kind"][:4] + " " + str(s["id"])[:8])
for t in d["tasks"]:
    ring(t["x"], t["z"], 22, (230, 0, 60), t["kind"])
for line in open("design/wild/lands/TAKEN.md", encoding="utf-8"):
    c = [c.strip() for c in line.strip().strip("|").split("|")]
    if len(c) >= 6 and c[0] == land and c[1] != "ring":
        ring(float(c[1]), float(c[2]), float(c[3]), (90, 0, 90), c[5])
if d["way"]:
    p.line([at(a[0], a[2]) for a in d["way"]], fill=(0, 0, 0), width=6)
img.save(out)
