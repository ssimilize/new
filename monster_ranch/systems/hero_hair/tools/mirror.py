"""
A private copy of the game in the temp folder, for films and tests of the head while other lanes are in the middle of an edit
in the shared kit. Only what has changed is copied. Nothing is ever copied back.

    python systems/hero_hair/tools/mirror.py [--keep packages/Wear/Poses.luau,...]      keep: leave these as they are in the copy
    prints the folder; then cd there and call the same tools as here
"""
import argparse, os, pathlib, shutil, sys, tempfile

ROOT = pathlib.Path(__file__).resolve().parents[3]
HOME = pathlib.Path(tempfile.gettempdir()) / "monster_ranch_hair"
FOLDERS = ("core", "packages", "content", "scripts", "systems", "tools", "tests")
SKIP = {"node_modules", "__pycache__", "build", ".git"}


def main(words):
    a = argparse.ArgumentParser()
    a.add_argument("--keep", default="")
    keep = {pathlib.PurePath(p).as_posix() for p in a.parse_args(words).keep.split(",") if p}
    seen, copied = set(), 0
    for name in FOLDERS:
        for folder, dirs, files in os.walk(ROOT / name):
            dirs[:] = [d for d in dirs if d not in SKIP]
            for file in files:
                src = pathlib.Path(folder) / file
                rel = src.relative_to(ROOT)
                seen.add(rel)
                to = HOME / rel
                if rel.as_posix() in keep and to.exists():
                    continue
                s = src.stat()
                if to.exists() and to.stat().st_mtime_ns == s.st_mtime_ns and to.stat().st_size == s.st_size:
                    continue
                to.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, to)
                copied += 1
    for src in ROOT.iterdir():
        if src.is_file() and src.suffix in (".json", ".toml", ".luaurc", ".luau") or src.name == ".luaurc":
            shutil.copy2(src, HOME / src.name)
    # What is gone here goes there too, or a deleted piece would live on.
    for name in FOLDERS:
        for folder, dirs, files in os.walk(HOME / name):
            for file in files:
                rel = (pathlib.Path(folder) / file).relative_to(HOME)
                if rel not in seen:
                    (HOME / rel).unlink()
    (HOME / "build" / "shots").mkdir(parents=True, exist_ok=True)
    (HOME / "build" / "logs").mkdir(parents=True, exist_ok=True)
    print(f"{copied} files copied to {HOME.as_posix()}")


main(sys.argv[1:])
