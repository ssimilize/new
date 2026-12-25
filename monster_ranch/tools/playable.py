"""A place file to play in Studio, built from the last commit, so nobody's half-finished edit is in it.

    python tools/playable.py play2                         build/studio/play2.rbxl from HEAD
    python tools/playable.py play2 core/client/UI a.luau   the same, with these files and folders as they are now
    python tools/playable.py play2 --now                   the whole folder as it is now
    python tools/playable.py play2 --shelves               and a player is not sent at joining what she needs later or never (packages/Shelf)
    python tools/playable.py play2 --all                   and what no player can reach yet is in it as well: clothes, furniture and rows of closed lands (scripts/closed)
    python tools/playable.py play2 --everything            and what opens later (content/Release, Later: the dreams) is in it
    python tools/playable.py play2 --checked               and Studio reads the types of all scripts when it opens it (some GB)
    python tools/playable.py play2 --try                   and the whole game has to start from exactly these files, server and client, before it is built

Never build over a place that is open in Studio: take a new name each time.
"""

import io
import os
import shutil
import subprocess
import sys
import tarfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TREE = os.path.join(ROOT, "build", "studio", "tree")
KEEP = ("boot", "content", "core", "packages", "scripts", "systems")


def run(command, cwd):
    done = subprocess.run(command, cwd=cwd, capture_output=True, text=True, encoding="utf8", errors="replace")
    if done.returncode != 0:
        sys.exit("failed: " + " ".join(command) + "\n" + done.stdout[-2000:] + done.stderr[-2000:])
    return done.stdout.strip()


def main():
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not names:
        sys.exit(__doc__)
    name, paths = names[0], names[1:]
    if os.path.isdir(TREE):
        shutil.rmtree(TREE)
    os.makedirs(TREE)
    if "--now" in sys.argv:
        paths = list(KEEP)
    else:
        blob = subprocess.run(["git", "archive", "--format=tar", "HEAD", "."], cwd=ROOT, capture_output=True, check=True)
        with tarfile.open(fileobj=io.BytesIO(blob.stdout)) as tar:
            members = [m for m in tar.getmembers() if m.name.split("/")[0] in KEEP or "/" not in m.name]
            tar.extractall(TREE, members=members, filter="data")
    for path in paths:
        source, target = os.path.join(ROOT, path), os.path.join(TREE, path)
        if os.path.isdir(source):
            shutil.rmtree(target, ignore_errors=True)
            shutil.copytree(source, target)
        else:
            os.makedirs(os.path.dirname(target), exist_ok=True)
            shutil.copy2(source, target)
    out = os.path.join(ROOT, "build", "studio", name + ".rbxl")
    print(run(["lune", "run", "scripts/project"], TREE))
    if "--all" not in sys.argv and os.path.isfile(os.path.join(TREE, "scripts", "closed.luau")):  # what no player can reach yet stays at home, before the two lists below are written
        print(run(["lune", "run", "scripts/closed", "--", "--out", *(["--everything"] if "--everything" in sys.argv else [])], TREE))
        run(["lune", "run", "scripts/project"], TREE)
    if os.path.isfile(os.path.join(TREE, "scripts", "kits.luau")):  # with it a phone reads a recipe only when its first thing is made
        run(["lune", "run", "scripts/kits", "--", "packages/Craft/Index.luau"], TREE)
    if "--shelves" in sys.argv:
        print(run(["lune", "run", "scripts/shelves", "--", "core/server/ShelfIndex.luau"], TREE))
    if os.path.isfile(os.path.join(TREE, "scripts", "strip.luau")):  # what only people read stays at home; the compiler proves that nothing else is gone
        print(run(["lune", "run", "scripts/strip", "--", *([] if "--checked" in sys.argv else ["--unchecked"]), "boot", "content", "core", "packages", "systems"], TREE))
    if "--try" in sys.argv:
        told = run(["lune", "run", "scripts/runtime/worker", "--", "core/tests/WildBoot.spec.luau"], TREE)
        if '"failed":0' not in told[-400:]:
            sys.exit("it does not start:\n" + told[-3000:])
        print("the whole game starts from these files: " + told.splitlines()[-1])
    run(["rojo", "build", "-o", out], TREE)
    if os.path.isfile(os.path.join(TREE, "scripts", "pack.luau")):  # 80 MB become 57, every block compared with what it was
        print(run(["lune", "run", "scripts/pack", "--", out], TREE))
    print("built " + out)


main()
