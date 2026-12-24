"""Actions: reads the whole game for everything that asks for a sound and checks it.

  python audio/studio/actions.py          writes audio/CALLS.md: every call, by system, with its sound; names nobody has are listed first
"""
import glob, os, re
from render import path

NAMES = set(re.findall(r'\n\t(?:\["([\w.]+)"\]|(\w+)) = \{', open(path("core", "client", "Stage", "Sounds.luau"), encoding="utf8").read()))
NAMES = {a or b for a, b in NAMES}
JOKES = {n for file, table in (("Jokes", "Jokes"), ("Awakes", "Awakes")) for n in re.findall(rf'\n{table}\["([\w.]+)"\] =', open(path("core", "client", "Stage", file + ".luau"), encoding="utf8").read())}
# What depends on a body: Make.size = ..., Make["ring.star"] = ..., and the powers.
JOKES |= {a or b for file in ("Sizes", "Wilds", "Golden", "Duels", "Touches", "Days") for a, b in re.findall(r'\n\t?Make(?:\["([\w.]+)"\]|\.(\w+)) =', open(path("core", "client", "Stage", file + ".luau"), encoding="utf8").read())}
JOKES |= {"power." + n for n in re.findall(r'\nP\.(\w+) =', open(path("core", "client", "Stage", "Wilds.luau"), encoding="utf8").read())}
JOKES |= {"law." + n for n in re.findall(r'\n\t(\w+) = function\(take\)', open(path("core", "client", "Stage", "Weathers.luau"), encoding="utf8").read())}
NAMES |= JOKES
moments = open(path("core", "client", "Stage", "Moments.luau"), encoding="utf8").read()
MOMENTS = {}
for block in re.split(r"\n\t(?=\S+ = (?:\{|function))", moments)[1:]:
    name = re.match(r'(?:\["([\w.]+)"\]|(\w+))', block)
    MOMENTS[name.group(1) or name.group(2)] = re.findall(r'sound = "([\w.]+)"', block)
CALL = re.compile(r'(Sound:Play|Sound:Voice|Sound:Note|Sound:Loop|:Sound|place:Say|Moment|Env\.sound|Env\.buzz|:Own|Reel\.sound|Reel\.short|Buzz|Band:\w+|:_?cue)\s*\(')
used, unknown, out = set(), [], []
for folder in sorted(glob.glob(path("systems", "*"))) + [path("core", "client", "UI"), path("core", "client", "Critters")]:
    rows = []
    for file in sorted(glob.glob(os.path.join(folder, "**", "*.luau"), recursive=True)):
        short = os.path.relpath(file, path()).replace("\\", "/")
        if "/tests/" in short or "/preview/" in short or "/server/" in short or "/core/tests" in short:
            continue
        text = open(file, encoding="utf8").read()
        for m in CALL.finditer(text):
            line = text.count("\n", 0, m.start()) + 1
            start = text.rfind("\n", 0, m.start()) + 1
            if text[start : m.start()].strip().startswith("--") or "function " in text[start : m.start()] and m.group(1) in (":Sound", ":_cue"):
                continue
            depth, k = 0, m.end() - 1
            while True:
                depth += {"(": 1, ")": -1}.get(text[k], 0)
                if depth == 0 or k >= len(text) - 1:
                    break
                k += 1
            args = re.sub(r"\s+", " ", text[m.end() : k])
            kind, parts = m.group(1), re.split(r",(?![^()]*\))", args)
            first = parts[3] if kind == "place:Say" and len(parts) > 3 else parts[0]  # (moment, since, when, sound)
            first = parts[1] if kind == "Reel.sound" else args if kind == "Reel.short" else first  # (when, sound), (when, { sounds })
            said = re.findall(r'"([\w.]+)"', re.sub(r'(?:[=~]=|\bor) "\w+"\)?(?= *[=~]=| *then|$)|[=~]= "\w+"', "", first))
            if kind == "Moment":
                sounds = [s for name in said for s in MOMENTS.get(name.rstrip("."), ["?"] if not name.endswith(".") else [])]
                unknown += [f"{short}:{line} moment {n}" for n in said if n not in MOMENTS and not n.endswith(".")]
            elif kind in ("Sound:Play", ":Sound", "Reel.sound", "Reel.short", "Env.sound", "place:Say"):
                sounds = said
                unknown += [f"{short}:{line} sound {n}" for n in said if n not in NAMES and not n.endswith(".")]
            else:
                sounds = []
            used.update(sounds)
            head = re.findall(r"\n(?:local )?function ([\w.:]+)", text[: m.start()])
            rows.append(f"| [{os.path.basename(file)}:{line}](../{short}#L{line}) | {head[-1] if head else ''} | `{kind}({args[:70]}{'...' if len(args) > 70 else ''})` | {', '.join(dict.fromkeys(sounds))} |")
    if rows:
        out.append(f"\n## {os.path.basename(folder)}\n\n| where | in | call | sound |\n|---|---|---|---|\n" + "\n".join(rows))
used.update(re.findall(r'sound = "(finale\.\w+)"', open(path("systems", "flight", "src", "client", "Tricks", "Duets.luau"), encoding="utf8").read()))
idle = sorted(n for n in NAMES if n not in used and not n.startswith("trick."))
head = "# Every call that makes a sound\n\nWritten by `python audio/studio/actions.py`; what the player does and hears is in ACTIONS.md.\n"
head += "\nAsked for, but nobody has it: " + ("; ".join(unknown) or "nothing") + ".\n\nThere, but nobody asks for it by name yet: " + ", ".join(idle) + ".\n"
open(path("audio", "CALLS.md"), "w", encoding="utf8", newline="\n").write(head + "\n".join(out) + "\n")
print(len(out), "systems;", sum(o.count("\n| [") for o in out), "calls; unknown:", unknown, "\nidle:", ", ".join(idle))
