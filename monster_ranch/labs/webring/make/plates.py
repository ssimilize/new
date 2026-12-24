"""python labs/webring/make/plates.py [1 2 3 4 props]     the meadow from four heights -> pics/meadow_<n>.webp, things in front -> pics/prop_<n>.webp
--again: without rendering, from what is in the temp folder"""
import subprocess, sys, tempfile
from pathlib import Path
from PIL import Image
here = Path(__file__).resolve().parent
def hours(im, w):
    """evening and night of the same meadow: the sky gets new colours, the land another light"""
    import numpy as np
    a = np.asarray(im).astype(np.float32) / 255
    h = a.shape[0]
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    v = np.linspace(0, 1, h, dtype=np.float32)[:, None]
    blue = np.clip((b - np.maximum(r, g * 0.92)) * 3.2, 0, 1) * np.clip((0.72 - v) * 12, 0, 1)   # what is sky and not cloud
    from PIL import ImageFilter
    blue = np.asarray(Image.fromarray((blue * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(1.2))).astype(np.float32)[..., None] / 255
    def ramp(stops):
        at = [s[0] for s in stops]
        return np.stack([np.interp(v[:, 0], at, [int(s[1][i:i + 2], 16) / 255 for s in stops]) for i in (0, 2, 4)], -1)[:, None, :].astype(np.float32)
    def light(tint, gamma):
        return np.clip(a ** gamma * np.array(tint, np.float32), 0, 1)
    for name, stops, tint, gamma in (("evening", [(0, "6a4fd0"), (0.28, "c65bd0"), (0.46, "ff7f8e"), (0.63, "ffc45e"), (1, "ffc45e")], (1.10, 0.86, 0.72), 1.12),
                                     ("night", [(0, "1a1570"), (0.35, "3a2fb0"), (0.63, "7a5be0"), (1, "7a5be0")], (0.50, 0.56, 1.02), 1.15)):
        out = light(tint, gamma) * (1 - blue) + ramp(stops) * blue
        Image.fromarray((np.clip(out, 0, 1) * 255).astype("uint8")).save(here.parent / f"pics/meadow_{w}_{name}.webp", quality=78, method=6)
want = [a for a in sys.argv[1:] if not a.startswith("-")] or ["1", "2", "3", "4", "props"]
tmp = Path(tempfile.gettempdir()) / "webring"
def shots(scene, out, *more):
    ready = sorted(out.glob("*.png"), key=lambda f: f.stat().st_mtime)
    if "--again" in sys.argv and ready: return ready  # only packs what is rendered
    for _ in range(4):
        r = subprocess.run([sys.executable, str(here / "shots.py"), scene, str(out), *more], capture_output=True, text=True, encoding="utf-8")
        if r.returncode != 75: break
    print(r.stdout[-300:] if r.returncode else scene, flush=True)
    return sorted(out.glob("*.png"), key=lambda f: (0 if "props" in str(out) else f.stat().st_mtime, f.name))
for w in want:
    if w == "props":
        for i, f in enumerate(shots("props", tmp / "props", "--size", "700x700")):
            im = Image.open(f).convert("RGBA"); im = im.crop(im.getchannel("A").point(lambda a: 255 if a > 6 else 0).getbbox())
            im.thumbnail((520, 520), Image.LANCZOS); im.save(here.parent / f"pics/prop_{i + 1}.webp", quality=82, method=6); print(i + 1, im.size)
    else:
        for f in shots(f"plates:{w},toon", tmp / f"plates{w}", "--size", "1600x940", "--scale", "2", "--sky")[-1:]:
            im = Image.open(f).convert("RGB").resize((2240, 1316), Image.LANCZOS)
            hours(im, w); im.save(here.parent / f"pics/meadow_{w}.webp", quality=80, method=6); print(w, (here.parent / f"pics/meadow_{w}.webp").stat().st_size // 1024, "KB", flush=True)
