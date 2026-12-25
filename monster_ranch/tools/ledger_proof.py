"""Proves that the test runner never calls a file green that it had to run (scripts/lib/ledger.luau). After a change to the runner or the loader:

  python tools/slot.py test python tools/ledger_proof.py            a small game of its own in build/ledger_proof: one thing after the other is
                                                                    changed in it, and exactly the specs that saw it must run again
  python tools/slot.py test python tools/ledger_proof.py --poison 12 [words]
        12 green files out of the real ledger, each in a copy of the game in which every file that is NOT in its list is broken. When it is
        still green there, its list is complete. words: only specs with one of these in their path
Ends with 0 when everything is as it should be. Nothing outside of build/ is touched.
"""
import json, os, random, re, shutil, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPECS = {
    "pure/tests/rules": 't.it("a", function() t.expect(t.Shared("Pure", "Rules").value).toBe(7) end)',
    "pure/tests/extra": 't.it("a", function() local s = t.Loader.game:GetService("ReplicatedStorage").Systems.Pure\n'
                        't.expect(s:FindFirstChild("Extra") == nil or s.Extra.Name == "Extra").toBe(true) end)',
    "pure/tests/helper": 'local Helper = require("./lib/Helper")\nt.it("a", function() t.expect(Helper.two).toBe(2) end)',
    "pure/tests/reads": 't.it("a", function() t.expect(#require("@lune/fs").readFile("systems/pure/note.md") > 0).toBe(true) end)',
    "pure/tests/names": 't.it("a", function() t.expect(#require("@lune/fs").readDir(t.Root .. "/systems/pure/src") > 0).toBe(true) end)',
    "pure/tests/absent": 't.it("a", function() t.expect(type(require("@lune/fs").isFile("systems/pure/later.txt"))).toBe("boolean") end)',
    "pure/tests/layout": 't.it("a", function() t.expect(#require("../../../scripts/lib/layout").systems(t.Root) > 3).toBe(true) end)',
    "pure/tests/env": 't.it("a", function() t.expect(require("@lune/process").env.LEDGER_PROOF ~= "no").toBe(true) end)',
    "pure/tests/clock": 't.it("a", function() t.expect(os.clock() > 0).toBe(true) end)',
    "fixture_counter/tests/server": 't.it("a", function() local h = t.TestKernel.new({ systems = { "fixture_counter" } })\n'
                                    't.expect(h:Call(h:Join(), "FixtureCounter.Add", { amount = 2 }).count).toBe(2) end)',
    "fixture_counter/tests/client": 't.it("a", function() local h = t.TestKernel.new({ systems = { "fixture_counter" } })\n'
                                    'local c = t.ClientHarness.new(h, h:Join())\nt.expect(c.kernel ~= nil).toBe(true) end)',
    "fixture_kit/tests/kit": 't.it("a", function() local kit = t.Loader.game:GetService("ReplicatedStorage").Systems.FixtureKit.Kit\n'
                             't.expect(#kit:GetChildren() > 3).toBe(true) end)',
}
ALL = {"systems/%s.spec.luau" % name for name in SPECS}
CLOCK = "pure/tests/clock"  # runs every time


def put(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    for _ in range(60):
        try:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(text)
            return
        except PermissionError:
            time.sleep(0.05)
    raise PermissionError(path)


def get(path):
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()


def lune():
    version = re.search(r'lune-org/lune@([\w.\-]+)"', get(os.path.join(ROOT, "rokit.toml")))[1]
    exe = os.path.join(os.path.expanduser("~"), ".rokit", "tool-storage", "lune-org", "lune", version, "lune.exe")
    return exe if os.path.exists(exe) else "lune"


def play(home, words, env=None):
    """Runs scripts/test in `home`: (files that ran, files that did not, red ones, summary, all it said)."""
    done = subprocess.run([lune(), "run", "scripts/test", "--", *words, "--jobs", "3", "--limit", "300"], cwd=home, capture_output=True,
                          env={**os.environ, "SLOT_HELD": "test", **(env or {})})
    said = (done.stdout + done.stderr).decode("utf-8", "replace")
    ran = set(re.findall(r"^(?:ok  |FAIL) (\S+)  \d+ passed, \d+ failed", said, re.M))
    kept = set(re.findall(r"^ok   (\S+)  \d+ passed, unchanged", said, re.M))
    red = set(re.findall(r"^FAIL (\S+)  ", said, re.M))
    found = re.search(r"^YARD_TEST_SUMMARY (.*)$", said, re.M)
    return ran, kept, red, json.loads(found[1]) if found else {}, said


def small():
    home = os.path.join(ROOT, "build", "ledger_proof")
    if os.path.isdir(home):
        shutil.rmtree(home)
    dull = shutil.ignore_patterns("*.txt", "tests", "*.md")
    for folder in ("scripts", "packages", "core/server", "core/client", "content", "boot"):
        shutil.copytree(os.path.join(ROOT, folder), os.path.join(home, folder), ignore=dull)
    shutil.copytree(os.path.join(ROOT, "core/tests/fixtures"), os.path.join(home, "systems"))
    os.makedirs(os.path.join(home, "tools"))
    for name in ("rokit.toml", ".luaurc", "tools/slot.py"):
        shutil.copy2(os.path.join(ROOT, name), os.path.join(home, name))

    def at(path):
        return os.path.join(home, path)

    for name, text in SPECS.items():
        put(at("systems/%s.spec.luau" % name), "return function(t)\n%s\nend\n" % text)
    put(at("systems/pure/src/shared/Rules.luau"), "return { value = require(script.Parent.Deep.Far) }\n")
    put(at("systems/pure/src/shared/Deep/Far.luau"), "return 7 -- a\n")
    put(at("systems/pure/tests/lib/Helper.luau"), 'return { two = require("./Deeper") + 1 }\n')
    put(at("systems/pure/tests/lib/Deeper.luau"), "return 1 -- a\n")
    put(at("systems/pure/note.md"), "a\n")
    fault = []
    systems = ["pure", "fixture_counter", "fixture_kit"]

    def step(what, expected, do=None, env=None, red=()):
        if do:
            do()
        want = ALL if expected == "all" else {"systems/%s.spec.luau" % n for n in (*expected, CLOCK)}
        ran, kept, bad, summary, said = play(home, systems, env)
        good = (ran == want and kept == ALL - want and bad == {"systems/%s.spec.luau" % n for n in red}
                and summary.get("files") == len(ALL) and summary.get("unchanged") == len(kept) and (summary.get("failed") == 0) == (not red))
        names = "all" if ran == ALL else ", ".join(sorted(re.sub(r"systems/|tests/|\.spec\.luau", "", n) for n in ran))
        print(("ok    " if good else "WRONG ") + f"{what}: ran {names}; {len(kept)} not", flush=True)
        if not good:
            fault.append(what)
            print(f"      too many: {sorted(ran - want)}\n      missing: {sorted(want - ran)}\n" + said[-1500:])

    def edit(path, old, new):
        def do():
            text = get(at(path))
            assert old in text, path
            put(at(path), text.replace(old, new, 1))
        return do

    def gone(path):
        return lambda: (shutil.rmtree if os.path.isdir(at(path)) else os.remove)(at(path))

    both = ("fixture_counter/tests/server", "fixture_counter/tests/client")
    step("the first time", "all")
    step("again, nothing changed", ())
    step("one character in a module two requires down", ("pure/tests/rules",), edit("systems/pure/src/shared/Deep/Far.luau", "-- a", "-- b"))
    step("one character in a helper's helper", ("pure/tests/helper",), edit("systems/pure/tests/lib/Deeper.luau", "-- a", "-- b"))
    step("one character in a package only the counter uses", both, edit("packages/Providers.luau", "\n", " \n"))
    step("one character in a file a spec reads as text", ("pure/tests/reads",), lambda: put(at("systems/pure/note.md"), "b\n"))
    step("a file that was asked for and was not there", ("pure/tests/absent",), lambda: put(at("systems/pure/later.txt"), "a"))
    step("it goes again", ("pure/tests/absent",), gone("systems/pure/later.txt"))
    step("a module nobody loads, whose name was asked for", ("pure/tests/extra", both[1]), lambda: put(at("systems/pure/src/shared/Extra.luau"), "return 1"))
    step("it is taken away", ("pure/tests/extra", both[1]), gone("systems/pure/src/shared/Extra.luau"))
    step("a file taken out of a folder somebody lists", ("fixture_kit/tests/kit", both[1]), gone("systems/fixture_kit/src/shared/Kit/moon.luau"))
    step("a new system", ("pure/tests/layout", *both), lambda: put(at("systems/newcomer/src/shared/Contract.luau"), "return function() return {} end"))
    step("one character in its contract", both, lambda: put(at("systems/newcomer/src/shared/Contract.luau"), "return function() return { } end"))
    step("the system is taken away", ("pure/tests/layout", *both), gone("systems/newcomer"))
    step("a new folder in one that a spec lists", ("pure/tests/names",), lambda: put(at("systems/pure/src/notes/a.md"), "a"))
    step("a variable of the environment", ("pure/tests/env",), env={"LEDGER_PROOF": "yes"})
    step("the variable is gone", ("pure/tests/env",))
    step("a value that makes it red", ("pure/tests/rules",), edit("systems/pure/src/shared/Deep/Far.luau", "7", "8"), red=("pure/tests/rules",))
    step("red runs again although nothing changed", ("pure/tests/rules",), red=("pure/tests/rules",))
    step("mended", ("pure/tests/rules",), edit("systems/pure/src/shared/Deep/Far.luau", "8", "7"))
    note = at("build/ledger/systems~pure~tests~reads.spec.luau.txt")
    step("half a file in the ledger", ("pure/tests/reads",), lambda: put(note, get(note)[:-30]))
    step("one character in the runner's own files", "all", edit("scripts/runtime/Expect.luau", "\n", " \n"))
    step("another Release.Set", "all", edit("content/Release.luau", 'local Set = "wild"', 'local Set = "sky"'))
    step("another lune in rokit.toml", "all", edit("rokit.toml", "\n", " \n"))
    many = [subprocess.Popen([lune(), "run", "scripts/test", "--", *systems, "--fresh", "--jobs", "2"], cwd=home, stdout=subprocess.DEVNULL,
                             env={**os.environ, "SLOT_HELD": "test"}) for _ in range(3)]
    codes = [run.wait() for run in many]
    left = [n for n in os.listdir(at("build/ledger")) if not n.endswith(".txt")]
    step(f"after three runs at once (ended with {codes}, {len(left)} pieces left)", ())
    if any(codes) or left:
        fault.append("three at once")
    print("the ledger is right" if not fault else f"WRONG: {', '.join(fault)}")
    return 1 if fault else 0


def poison(count, words):
    """The other way round: nothing in the ledger may be missing. Works on copies, so nobody's files are touched."""
    ledger, home = os.path.join(ROOT, "build", "ledger"), os.path.join(ROOT, "build", "ledger_poison")
    tops = ("packages", "content", "core", "boot", "systems", "labs", "scripts/evening", "tools", "design/wild")
    entries = []
    for name in os.listdir(ledger):
        spec = name[:-4].replace("~", "/")
        if name.endswith(".txt") and (not words or any(w in spec for w in words)) and os.path.exists(os.path.join(ROOT, spec)):
            text = get(os.path.join(ledger, name))
            if text.endswith("\nend\n"):
                entries.append((spec, int(re.search(r"^green (\d+)", text, re.M)[1]), set(re.findall(r"^\w+\tfile\t(.*)$", text, re.M))))
    said = ""
    for i in range(0, len(entries), 300):  # Windows takes 32,000 letters in one command
        said += subprocess.run([lune(), "run", "scripts/test", "--", *[e[0] for e in entries[i:i + 300]], "--always"], cwd=ROOT,
                               capture_output=True, text=True, encoding="utf-8", env={**os.environ, "SLOT_HELD": "test"}).stdout
    same = set(re.findall(r"^SAME (\S+)", said, re.M))
    entries = [e for e in entries if e[0] in same]  # the others would run anyway
    random.shuffle(entries)
    if os.path.isdir(home):
        shutil.rmtree(home)
    keep, state = {}, {}
    for top in tops:
        for folder, folders, names in os.walk(os.path.join(ROOT, top)):
            folders[:] = [n for n in folders if n not in ("__pycache__", "node_modules", "out", "preview")]
            for name in names:
                if name.endswith((".luau", ".txt", ".md", ".json")):
                    path = os.path.join(folder, name)
                    keep[os.path.relpath(path, ROOT).replace("\\", "/")] = path
    shutil.copytree(os.path.join(ROOT, "scripts"), os.path.join(home, "scripts"))
    for name in ("rokit.toml", ".luaurc"):
        shutil.copy2(os.path.join(ROOT, name), os.path.join(home, name))
    # a folder in which nothing of these kinds lies still has a name somebody may have asked for
    for top in ("systems", "core", "content", "packages"):
        for folder, folders, _ in os.walk(os.path.join(ROOT, top)):
            os.makedirs(os.path.join(home, os.path.relpath(folder, ROOT)), exist_ok=True)
    fault, tried = [], 0
    for spec, passed, files in entries[:count]:
        tried += 1
        broken = 0
        for path, source in keep.items():
            want = path in files or path.startswith("scripts/") or path == "core/server/Storable.luau"  # the runner's own
            broken += not want
            if state.get(path) != want:
                put(os.path.join(home, path), get(source) if want else 'error("POISON: not in the list of the ledger")\n')
                state[path] = want
        done = subprocess.run([lune(), "run", "scripts/runtime/worker", "--", spec], cwd=home, capture_output=True).stdout.decode("utf-8", "replace")
        good = f'#done {{"passed":{passed},"failed":0}}' in done
        print(("ok    " if good else "WRONG ") + f"{spec}: {passed} cases green with {broken} other files broken, {len(files)} whole", flush=True)
        if not good:
            fault.append(spec)
            print("      " + done[-700:])
    print(f"{tried} lists tried, " + ("none is green and unchanged" if not tried else "all complete" if not fault else f"NOT COMPLETE: {', '.join(fault)}"))
    return 1 if fault or not tried else 0


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[1] == "--poison":
        sys.exit(poison(int(sys.argv[2]), sys.argv[3:]))
    elif len(sys.argv) > 1:
        sys.exit(__doc__)
    sys.exit(small())
