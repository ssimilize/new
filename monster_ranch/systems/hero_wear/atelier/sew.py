"""The clothes atelier: outfits modelled in Blender on the real body of the hero, from measures of the drawn sheet.

  python systems/hero_wear/atelier/sew.py surge sheet            the four views of the sheet, drawn like the sheet
  python systems/hero_wear/atelier/sew.py surge photo            the same model in soft light, to see its form
  python systems/hero_wear/atelier/sew.py surge sheet,photo --only wax     some garments only;  --save keeps outfit.blend

Before that, once per outfit: tools/cells.py, tools/fit.py (measures) and atelier/mannequin.luau (the body).
Pictures land in build/tailor/<set>/. Blender runs without a window and waits its turn (the queue of the pets' atelier).
"""
import ctypes
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
GAME = HERE.parents[2]
FORGE = GAME.parents[3] / "monster-ranch-idle/tools/forge"
sys.path.insert(0, str(FORGE))
from forge import BLENDER, SKIP, slot  # noqa: E402

NOISE = (*SKIP, "Mem:", "Saved", "Color management", "Blender quit", "cycles ")


def main(args):
    hold = slot()  # noqa: F841  kept until this process ends
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = ctypes.c_void_p
    me = ctypes.c_void_p(k.GetCurrentProcess())
    k.SetPriorityClass(me, 0x20)  # a lowered one gets next to nothing on this PC; two cores stay free instead
    mask, whole = ctypes.c_size_t(), ctypes.c_size_t()
    if k.GetProcessAffinityMask(me, ctypes.byref(mask), ctypes.byref(whole)):
        k.SetProcessAffinityMask(me, ctypes.c_size_t(whole.value & ~3))
    began = time.time()
    p = subprocess.Popen(
        [BLENDER, "-b", "--factory-startup", "--python-exit-code", "3", "--python", str(HERE / "inside.py"), "--", *args],
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace", cwd=GAME,
    )
    for line in p.stdout:
        if line.strip() and not any(s in line for s in NOISE):
            print(f"{time.time() - began:5.1f} {line.rstrip()}", flush=True)
    return p.wait()


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]) if len(sys.argv) > 2 else print(__doc__))
