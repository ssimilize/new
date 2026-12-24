"""pick.py <take> <out> <columns> <shot:second> ...     single pictures of a take on one sheet, with their numbers; one after the other"""
import json, subprocess, sys
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, "labs/pitch")
from snap import numbers
take, out, columns, want = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4:]
shots = {s["name"]: s for s in json.load(open(f"build/pitch/raw/{take}.json"))["shots"]}
w, h = 1920 // columns, 1080 // columns
sheet = Image.new("RGB", (columns * w, -(-len(want) // columns) * h))
d = ImageDraw.Draw(sheet)
for i, one in enumerate(want):
    shot, t = one.split(":")
    raw = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-threads", "2", "-ss", str(shots[shot]["start"] + float(t)), "-i", f"build/pitch/raw/{take}_window.mkv", "-frames:v", "1",
                          "-vf", "crop=1920:1080:8:196,format=rgb24", "-f", "rawvideo", "-"], capture_output=True, check=True).stdout
    im = Image.fromarray(np.frombuffer(raw, np.uint8).reshape(1080, 1920, 3))
    at = (i % columns * w, i // columns * h)
    sheet.paste(im.resize((w, h), Image.LANCZOS), at)
    d.text((at[0] + 6, at[1] + 4), f"{one}  {numbers(im)}", fill="white", stroke_width=2, stroke_fill="black")
sheet.save(f"build/pitch/f/{out}.jpg", quality=90)
