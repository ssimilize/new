"""Draws build/tmp/puppet.json (see puppet.luau): python systems/hero/tools/puppet.py [out]"""
import json
import sys
from PIL import Image, ImageDraw

out = sys.argv[1] if len(sys.argv) > 1 else "puppet"
data = json.load(open("build/tmp/puppet.json", encoding="utf8"))
W, H, S, BIG = 118, 150, 17.0, 2
LEFT, RIGHT, SKIN, BODY = (70, 120, 220), (222, 84, 70), (252, 214, 184), (250, 250, 250)
rows = data["rows"]
wide = max(len(r["pictures"]) for r in rows)
sheet = Image.new("RGB", (W * wide * BIG, (H + 14) * len(rows) * BIG), (188, 214, 236))
draw = ImageDraw.Draw(sheet)
for y, row in enumerate(rows):
    top = y * (H + 14) * BIG
    draw.text((6, top + 3), f"{row['name']}  {row['seconds']} s", fill=(20, 20, 40), font_size=20)
    for x, picture in enumerate(row["pictures"]):
        cx, floor = (x + 0.5) * W * BIG, top + (H + 6) * BIG
        J = picture["joints"]

        def at(p):
            return cx + p[0] * S * BIG, floor - p[1] * S * BIG

        def off(name, a, b, c):  # right, up, ahead of a joint
            j = J[name]
            return [j[i] + a * j[9 + i] + b * j[6 + i] + c * j[3 + i] for i in range(3)]

        draw.line([(cx - W, floor), (cx + W, floor)], fill=(150, 180, 206), width=2)
        parts = []

        def limb(a, b, thick, colour):
            parts.append(((a[2] + b[2]) / 2, "l", a, b, thick, colour))

        def ball(a, r, colour):
            parts.append((a[2], "b", a, r, colour))

        for side, colour in (("left", LEFT), ("right", RIGHT)):
            shoulder, elbow, wrist = (J[side + n][:3] for n in ("shoulder", "elbow", "wrist"))
            hip, knee, ankle = (J[side + n][:3] for n in ("hip", "knee", "ankle"))
            hand = off(side + "wrist", 0, -0.24, 0)
            limb(shoulder, elbow, 0.36, colour)
            limb(elbow, wrist, 0.3, colour)
            ball(hand, 0.2, SKIN)
            limb(hip, knee, 0.48, colour)
            limb(knee, ankle, 0.42, colour)
            limb(off(side + "ankle", 0, -0.22, 0.45), off(side + "ankle", 0, -0.22, -0.18), 0.3, tuple(c // 2 for c in colour))
        limb(off("waist", 0, -0.2, 0), off("neck", 0, -0.35, 0), 0.95, BODY)
        head = off("neck", 0, data["head"], 0)
        ball(head, 0.95, SKIN)
        h = J["neck"]
        for a in (-0.36, 0.36):
            eye = [head[i] + a * h[9 + i] - 0.05 * h[6 + i] + 0.86 * h[3 + i] for i in range(3)]
            parts.append((eye[2] + 0.1 if eye[2] > head[2] else -99, "b", eye, 0.12, (40, 30, 60)))
        nose = off("neck", 0, data["head"] + 0.95, 0)
        parts.append((head[2] - 0.01, "b", nose, 0.16, (120, 80, 200)))
        for part in sorted(parts, key=lambda p: p[0]):
            if part[0] == -99:
                continue
            if part[1] == "l":
                _, _, a, b, thick, colour = part
                r = thick * S * BIG / 2
                a, b = at(a), at(b)
                for grow, c in ((2, (30, 30, 50)), (0, colour)):
                    draw.line([a, b], fill=c, width=int(2 * (r + grow)))
                    for p in (a, b):
                        draw.ellipse([p[0] - r - grow, p[1] - r - grow, p[0] + r + grow, p[1] + r + grow], fill=c)
            else:
                _, _, a, r, colour = part
                a, r = at(a), r * S * BIG
                draw.ellipse([a[0] - r, a[1] - r, a[0] + r, a[1] + r], fill=colour, outline=(30, 30, 50), width=2)
        draw.text((x * W * BIG + 6, floor - 26), f"{picture['time']:.1f} {picture['face']}", fill=(60, 70, 100), font_size=15)
sheet = sheet.resize((sheet.width // BIG, sheet.height // BIG), Image.LANCZOS)
sheet.save(f"build/shots/{out}.png")
print(sheet.size, f"build/shots/{out}.png")
