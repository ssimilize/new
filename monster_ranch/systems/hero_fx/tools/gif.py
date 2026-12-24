"""Smooth GIFs of the awakenings: the whole film of a set as the player sees it, fifteen pictures a second.

  python tools/slot.py shot python systems/hero_fx/tools/gif.py dragonlord comet      these sets, one after the other
  python tools/slot.py shot python systems/hero_fx/tools/gif.py all                   every set that has none yet
  python systems/hero_fx/tools/gif.py --frames <folder> dragonlord                    from pictures that are there already

Writes build/gifs/<set>.gif and build/gifs/check/<set>.jpg (every eighth picture, to look at). Started through slot.py it waits in
the line once, not once for every film; a set whose GIF is there is left out unless --again is given.
"""
import argparse, os, re, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "build/gifs"
# The game steps thirty times a second; every second step is a picture, so all are equally far apart.
EVERY, STEPS = 2, 30
SCENE = """return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Hero = require(game:GetService("Players").LocalPlayer.PlayerScripts.Core.Hero)
	local times = {}
	for i = 1, math.floor(Hero.Make.piece("awakening/%(set)s").seconds * %(steps)d / %(every)d) do
		times[i] = i * %(every)d / %(steps)d - 0.001
	end
	P.awaken(s, "%(set)s", times)
end
"""


def sets() -> list[str]:
    folder = ROOT / "systems/hero_fx/src/shared/Wear/awakening"
    return sorted(p.stem for p in folder.glob("*.luau"))


def number(path: Path) -> int:
    return int(re.findall(r"\d+", path.stem)[-1])


def pictures(folder: Path) -> list[Path]:
    return sorted((p for p in folder.glob("*.png") if re.search(r"-\d+$", p.stem)), key=number)


def gif(name: str, folder: Path, wide: int) -> None:
    from PIL import Image

    files = pictures(folder)
    if len(files) < 30:
        sys.exit(f"{name}: only {len(files)} pictures in {folder}")
    (OUT / "check").mkdir(parents=True, exist_ok=True)
    pattern = str(folder / re.sub(r"\d+$", "%02d", files[0].stem)) + ".png"
    look = (
        f"scale={wide}:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=256:stats_mode=full[p];"
        "[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle"
    )
    out = OUT / f"{name}.gif"
    made = subprocess.run(
        ["ffmpeg", "-y", "-v", "error", "-threads", "2", "-framerate", str(STEPS / EVERY), "-start_number", str(number(files[0])),
         "-i", pattern, "-filter_complex", look, "-loop", "0", str(out)],
        capture_output=True, text=True,
    )
    if made.returncode:
        sys.exit(made.stderr)
    some = files[::8]
    small = [Image.open(p).convert("RGB").resize((320, 180), Image.LANCZOS) for p in some]
    sheet = Image.new("RGB", (320 * 5, 180 * ((len(small) + 4) // 5)))
    for i, picture in enumerate(small):
        sheet.paste(picture, (i % 5 * 320, i // 5 * 180))
    sheet.save(OUT / "check" / f"{name}.jpg", quality=82)
    print(f"GIF {name} {out.stat().st_size / 2**20:.1f} MB, {len(files)} pictures: {out.as_posix()}", flush=True)


def film(name: str, wide: int) -> bool:
    scene = OUT / "scenes" / f"{name}.scene.luau"
    scene.parent.mkdir(parents=True, exist_ok=True)
    scene.write_text(SCENE % {"set": name, "steps": STEPS, "every": EVERY}, encoding="utf8", newline="\n")
    folder = OUT / "frames" / name
    began = time.time()
    done = subprocess.run(
        [sys.executable, str(ROOT / "tools/shot.py"), str(scene), "--out", str(folder), "--strip", "0", "--size", "640x360", "--time"],
        cwd=ROOT, capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    if done.returncode:
        said = [line for line in (done.stdout + done.stderr).splitlines() if not line.endswith(".png")]
        print(f"FAIL {name} code {done.returncode}: {' | '.join(said[-6:])[-500:]}", flush=True)
        return False
    gif(name, folder, wide)
    shutil.rmtree(folder, ignore_errors=True)
    print(f"  {name}: {time.time() - began:.0f} s", flush=True)
    return True


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("sets", nargs="+")
    parser.add_argument("--wide", type=int, default=640)
    parser.add_argument("--again", action="store_true")
    parser.add_argument("--frames", type=Path)
    o = parser.parse_args()
    if o.frames:
        gif(o.sets[0], o.frames, o.wide)
        return
    names = sets() if o.sets == ["all"] else o.sets
    failed = [n for n in names if (o.again or not (OUT / f"{n}.gif").is_file()) and not film(n, o.wide)]
    print("ALL DONE" + (f", failed: {' '.join(failed)}" if failed else ""), flush=True)


main()
