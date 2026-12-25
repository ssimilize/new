"""Draws the shots of dry.spec: python systems/train/tools/draw.py story [part of a label: that one alone, large]. The painter is the glance of the land."""
import json, re, subprocess, sys
from pathlib import Path
name, only = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else ""
D = Path("build/labs/train"); shots = sorted((D / "dry" / name).glob("*.json")); shots = [f for f in shots if only in f.stem]
views = [json.loads(f.read_text()) for f in shots]
run = lambda *a: subprocess.run(a, check=True, capture_output=True, text=True, encoding="utf8", errors="replace")
print(run("lune", "run", "systems/train/tools/kit", "--", str(D / "dry" / name), str(D / "kit.json")).stdout[-600:])
kit = json.loads((D / "kit.json").read_text())
outside = [v for v in views if v["eye"][1] > -100]
(D / "views.txt").write_text("\n".join(f"v{i} {v['eye'][0]:.1f} {v['eye'][2]:.1f} {v['eye'][1]:.1f} {v['to'][0]:.1f} {v['to'][2]:.1f} {v['to'][1]:.1f} {v['fov']:.0f}" for i, v in enumerate(outside)))
if outside:
    run("lune", "run", "systems/land/tools/glance/glance", "--", str(D / "views.txt"), str(D / "ground.json"), "1")
    for v, g in zip(outside, json.loads((D / "ground.json").read_text())["views"]): v["ground"], v["tiles"] = g["ground"], g["tiles"]
for v in views: v.setdefault("ground", []); v.setdefault("tiles", [])
used = {t[0] for v in views for t in v["things"]}
lacks = sorted(used - set(kit)); print("without a shape:", lacks[:12])
(D / "look.json").write_text(json.dumps({"views": views, "kit": {k: p for k, p in kit.items() if k in used}}))
s = Path("systems/land/tools/glance/glance.py").read_text(encoding="utf8").replace("build/labs/glance.json", "build/labs/train/look.json")
s = s.replace("for name, at, scale, colour in v[\"things\"]:", "for name, at, scale, colour, *form in v[\"things\"]:").replace("p = (V * scale) @ R.T", "p = (V * scale * np.array(form[0] if form else (1, 1, 1), np.float32)) @ R.T")
s = s.replace("img = np.where(hit[..., None], img * (1 - fog)", "img = np.where(hit[..., None], img * (1 - fog)")
(D / "glance_dry.py").write_text(s, encoding="utf8")
print(run(sys.executable, str(D / "glance_dry.py"), "x", "--keep", "--size", "1600x900" if only else "800x450", "--out", str(D / f"{name}{only}.jpg")).stdout.strip().splitlines()[-1])
