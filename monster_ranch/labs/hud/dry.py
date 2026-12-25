"""Quick pictures of the hud and its kit: the same scene runner and the same drawing as tools/shot.py, but in a small copy of the game that
has nothing but the interface (no worlds, monsters, sound). Seconds and some hundred MB instead of minutes and gigabytes.

    python labs/hud/dry.py <scene in systems/hud/preview> [--size 568x320] [--scale 2] [--strip 3] [--out folder]
    python labs/hud/dry.py --test [words]    the specs of systems/hud in the same copy, or only those with these words
"""
import argparse, json, os, shutil, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
import shot, slot as slots  # noqa: E402

LEFT_OUT = {"core/client/Stage", "core/client/Critters", "core/client/World", "core/client/Hero", "content/pets", "core/tests"}


def copy(to: Path, out: set):
    for folder in ("packages", "content", "core", "boot", "scripts", "systems/hud", "systems/hills"):  # hills: the map shows their patches
        base = ROOT / folder

        def leave(where, names):
            here = Path(where).relative_to(ROOT).as_posix()
            return [n for n in names if f"{here}/{n}" in out or n.endswith((".png", ".jpg"))]

        shutil.copytree(base, to / folder, ignore=leave)
    for file in ("rokit.toml", "game.json", "default.project.json", "budgets.json"):
        if (ROOT / file).is_file():
            shutil.copy(ROOT / file, to / file)


parser = argparse.ArgumentParser()
parser.add_argument("scene", nargs="?")
parser.add_argument("--size", default="568x320")
parser.add_argument("--scale", default="")
parser.add_argument("--strip", type=int, default=3)
parser.add_argument("--out")
parser.add_argument("--test", nargs="?", const="hud")
o = parser.parse_args()
began = time.time()
work = Path(tempfile.mkdtemp(prefix="hud-dry-"))
try:
    copy(work / "game", {"content/pets", "core/tests"} if o.test else LEFT_OUT)  # a spec boots the whole game, only without the meshes of the pets
    lune = str(Path.home() / ".rokit/bin/lune.exe")
    out = Path(o.out).resolve() if o.out else ROOT / "build/shots" / f"dry_{o.scene}_{o.size}"
    if o.test:
        code = subprocess.run([lune, "run", "scripts/test", "--", o.test, "--jobs", "1", "--limit", "300"], cwd=work / "game").returncode
        print(f"{time.time() - began:.0f} s")
        sys.exit(code)
    width, height = o.size.split("x")
    scale = o.scale or ("2" if int(width) < 700 else "1")
    (work / "draw").mkdir()
    code, lines = shot.run([lune, "run", "scripts/scene", "--", f"systems/hud/preview/{o.scene}.scene.luau", (work / "draw").as_posix(), width, height],
                           100, None, None, cwd=work / "game")
    shot.tell(lines)
    ran = time.time()
    if not (work / "draw/scene.json").is_file():
        sys.exit(1)
    with slots.take("draw", say=True) as place:
        code, lines = shot.run(["node", str(shot.SNAPSHOT / "render.mjs"), str(work / "draw"), scale, shot.roblox_content(), str(shot.ART)], 200, place)
    shot.tell(lines)
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.png"):
        old.unlink()
    files, labels = [], []
    for i, one in enumerate(json.loads((work / "draw/scene.json").read_text(encoding="utf-8"))["shots"]):
        source = work / "draw" / f"shot-{i}.png"
        if source.is_file():
            files.append(out / f"{i + 1:02}_{one['label'].replace(' ', '_')}.png")
            labels.append(one["label"])
            shutil.move(source, files[-1])
    if o.strip and len(files) > 1:
        shot.make_strip(files, labels, min(o.strip, len(files)), out / "strip.png")
    print(out.as_posix(), len(files), f"pictures; scene {ran - began:.0f} s, all {time.time() - began:.0f} s")
finally:
    shutil.rmtree(work, ignore_errors=True)
