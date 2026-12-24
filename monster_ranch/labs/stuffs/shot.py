"""Pictures of this lab without Studio: python labs/stuffs/shot.py one [the options of tools/shot.py]     scenes/one.luau -> build/labs/stuffs/one/

The picture tool runs the game's own tree. This puts Stuffs and Form beside it (ReplicatedStorage.Systems.Stuffs), in build/, and draws the scene.
What the scene should show comes from the environment: STUFF_ARGS="staticat,3" (the scene reads it as ARGS).
"""
import os
import shutil
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
WORK = os.path.join(ROOT, "build", "labs", "stuffs")
sys.path.insert(0, os.path.join(ROOT, "tools"))
import shot  # noqa: E402


def prepare(scene):
    home = os.path.join(WORK, "systems", "stuffs", "src", "shared")
    os.makedirs(home, exist_ok=True)
    for name in ("Stuffs.luau", "Form.luau"):
        shutil.copy(os.path.join(HERE, name), home)
    with open(os.path.join(ROOT, "scripts", "scene.luau"), encoding="utf8") as fh:
        text = fh.read()
    text = text.replace('require("./', 'require("../../../scripts/')
    old = "\tboot({ systems = {} })\n\tlocal env"
    assert old in text
    text = text.replace(old, '\tLoader.mount("build/labs/stuffs/systems")\n' + old)
    with open(os.path.join(WORK, "scene.luau"), "w", encoding="utf8", newline="\n") as fh:
        fh.write(text)
    made = os.path.join(WORK, "scenes", scene + ".luau")
    os.makedirs(os.path.dirname(made), exist_ok=True)
    with open(os.path.join(HERE, "scenes", scene + ".luau"), encoding="utf8") as fh:
        body = fh.read()
    with open(made, "w", encoding="utf8", newline="\n") as fh:
        fh.write("local ARGS = string.split(%s, ',') " % repr(os.environ.get("STUFF_ARGS", "")) + body)
    return made


if __name__ == "__main__":
    scene = sys.argv[1]
    made = prepare(scene)
    run = shot.run
    shot.run = lambda args, *more, **named: run(["build/labs/stuffs/scene" if a == "scripts/scene" else a for a in args], *more, **named)
    sys.argv = ["shot.py", made, "--out", os.path.join(WORK, os.environ.get("STUFF_OUT", scene))] + sys.argv[2:]
    sys.exit(shot.main())
