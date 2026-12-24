"""
Before and after, one under the other: the same head piece from the same places (tools/before.luau).

    python systems/hero_hair/tools/strip.py <out> hair_duskfall hat_sharkhood ...     from build/shots/before and build/shots/after
        HH_ROW=0 only the four sides (default), 1 only run, flight, dive and awakening, 01 both
    -> build/shots/<out>.png and <temp>/monster_ranch_look/<out>.jpg, ready to be opened
"""
import os, pathlib, sys, tempfile
from PIL import Image, ImageDraw, ImageFont

SHOTS = pathlib.Path(__file__).resolve().parents[3] / "build/shots"
W, H = 420, 460
which = os.environ.get("HH_ROW", "0")
font = ImageFont.load_default(26)
rows = []
for name in sys.argv[2:]:
    for r in which:
        for folder, word in (("before", "before"), ("after", "now")):
            image = Image.open(SHOTS / folder / (name + ".png")).convert("RGB")
            row = image.crop((0, int(r) * H + (60 if r == "0" else 0), image.width, (int(r) + 1) * H))
            pen = ImageDraw.Draw(row)
            pen.text((14, row.height - 42), "%s  %s" % (name.split("_", 1)[1], word), font=font, fill=(20, 24, 60))
            rows.append(row)
wide = max(r.width for r in rows)
whole = Image.new("RGB", (wide, sum(r.height for r in rows)), (255, 255, 255))
y = 0
for r in rows:
    whole.paste(r, (0, y))
    y += r.height
whole.save(SHOTS / (sys.argv[1] + ".png"))
home = pathlib.Path(tempfile.gettempdir()) / "monster_ranch_look"
home.mkdir(exist_ok=True)
small = whole.resize((1400, whole.height * 1400 // whole.width), Image.LANCZOS)
small.save(home / (sys.argv[1] + ".jpg"), quality=86)
print(home / (sys.argv[1] + ".jpg"), small.size)
