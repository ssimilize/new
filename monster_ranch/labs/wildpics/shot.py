"""python labs/wildpics/shot.py <scene> [<scene> ...] [--full]    pictures of labs/wildpics/scenes/<scene>.luau, all in one turn of the queue
Without --full: 960 x 540, for a look; --try: a scene that asks for TRY shows its variants, left in the temp folder. --full: 1600 x 900 at two pixels a point, made half as large, a JPG in out/."""
import os, shutil, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image
here = Path(__file__).resolve().parent
root = Path(os.environ.get("WILDPICS_ROOT", here.parents[1]))  # another copy of the game, while somebody works on this one
names, full = [a for a in sys.argv[1:] if a[0] != "-"], "--full" in sys.argv
tmp = Path(tempfile.gettempdir()) / "wildpics"; tmp.mkdir(exist_ok=True)


def write(to, names):
    text = (here / "lib.luau").read_text(encoding="utf-8") + f"local TRY = {str('--try' in sys.argv).lower()}\nlocal ALL = {{}}\n"
    for n in names:
        text += "ALL[#ALL + 1] = (function()\n" + (here / f"scenes/{n}.luau").read_text(encoding="utf-8") + "\nend)()\n"
    text += "return function(s)\n\tfor i, one in ALL do\n\t\tif i > 1 then s:Play({ systems = {} }) end\n\t\tone(s)\n\tend\nend\n"
    to.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    key = names[0] if len(names) == 1 else "set_" + "_".join(n[:4] for n in names)
    scene, out = tmp / f"wp_{key}.luau", tmp / key
    write(scene, names)
    if out.exists(): shutil.rmtree(out)
    r = subprocess.run([sys.executable, str(root / "tools/shot.py"), str(scene), "--out", str(out), "--strip", "0", "--time",
        "--size", "1600x900" if full else "960x540", "--scale", "2" if full else "1.5"], cwd=root)
    pngs = sorted(out.glob(f"wp_{key}*.png"))
    if len(pngs) == len(names):
        for name, png in zip(names, pngs):
            if not full:
                shutil.copy(png, tmp / f"{name}.png")
                continue
            im = Image.open(png).convert("RGB").resize((1600, 900), Image.LANCZOS)
            for q in range(92, 40, -3):
                to = here / f"out/{name}.jpg"
                im.save(to, quality=q, optimize=True, progressive=True, subsampling=0)
                if to.stat().st_size < 450_000: break
            print(to, q, to.stat().st_size // 1024, "KB")
    sys.exit(r.returncode)
