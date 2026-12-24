"""A packed line of pets on the real ranch without Studio: every form stands, walks, sits, sleeps, cheers and shows all her own tricks.

    python labs/film/strip.py mossbun            baby, teen and adult -> build/strips/mossbun_1/ ... _3/ with a strip of all pictures
    python labs/film/strip.py mossbun --form 2   only the teen

Look at every picture before the line goes to Studio: something through an eye, a mouth or another part, a hole, a spike, feet that
float or sink, a part that is missing. tools/shot.py keeps its own queue, so the forms are drawn one beside the other.
"""
import argparse
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("line")
    a.add_argument("--form", type=int, action="append")
    a = a.parse_args()
    folder = os.path.join(ROOT, "content", "pets", a.line)
    if not os.path.isdir(folder):
        sys.exit(f"{a.line} is not packed yet: python tools/pets.py --kit {a.line}")
    forms = a.form or [n for n in (1, 2, 3, 4) if os.path.exists(os.path.join(folder, f"{n}-01.txt"))]
    text = open(os.path.join(HERE, "strip.scene.txt"), encoding="utf-8").read()
    os.makedirs(os.path.join(ROOT, "build", "strips"), exist_ok=True)
    runs = []
    for form in forms:
        scene = f"build/strips/{a.line}_{form}.scene.luau"
        with open(os.path.join(ROOT, scene), "w", encoding="utf-8", newline="\n") as f:
            f.write(text.replace("LINE", a.line).replace("FORM", str(form)))
        out = f"build/strips/{a.line}_{form}"
        runs.append((out, subprocess.Popen([sys.executable, "tools/shot.py", scene, "--strip", "4", "--out", out], cwd=ROOT)))
    worst = 0
    for out, run in runs:
        code = run.wait()
        worst = max(worst, code)
        print(f"{out}: {'drawn' if code == 0 else f'ended with {code}'}")
    sys.exit(worst)


if __name__ == "__main__":
    main()
