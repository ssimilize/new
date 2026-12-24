"""The project of the open world, whatever game content/Release.luau plays today: python labs/body/wild.py -> build/labs/wild.project.json

Changes no shared file. `project()` gives it to build.py; the paths in it are still those of the root.
"""
import json
import os
import re
import subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "build", "labs")


def change(text, old, new):
    text, count = re.subn(old, new, text)
    assert count == 1, f"{old}: {count} times"
    return text


def project():
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(ROOT, "content", "Release.luau"), encoding="utf8") as fh:
        release = change(fh.read(), r'local Set = "\w+"', 'local Set = "wild"')
    with open(os.path.join(OUT, "Release.luau"), "w", encoding="utf8", newline="\n") as fh:
        fh.write(release)
    with open(os.path.join(ROOT, "scripts", "project.luau"), encoding="utf8") as fh:
        script = fh.read()
    script = change(script, r'require\("\./lib/layout"\)', 'require("../../scripts/lib/layout")')
    script = change(script, r'require\("\.\./content/Release"\)', 'require("./Release")')
    script = change(script, r'local OUT = "[^"]+"', 'local OUT = "build/labs/wild.project.json"')
    made = os.path.join(OUT, "wild_project.luau")
    with open(made, "w", encoding="utf8", newline="\n") as fh:
        fh.write(script)
    subprocess.run(["lune", "run", "build/labs/wild_project.luau"], cwd=ROOT, check=True)
    with open(os.path.join(OUT, "wild.project.json"), encoding="utf8") as fh:
        return json.load(fh)


if __name__ == "__main__":
    tree = project()["tree"]
    print(tree["Workspace"], "looks:", len(tree["MaterialService"]))
